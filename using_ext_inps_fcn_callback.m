function simTimesToWallClockTimesMap = using_ext_inps_fcn_callback( ...
    commInterval, ...
    simTimeoutInSeconds)
arguments
    commInterval {mustBePositive, mustBeInteger} = 1
    simTimeoutInSeconds {mustBePositive, mustBeInteger} = 60
end
    
    mdl = "input_times_two";

    si0 = Simulink.SimulationInput(mdl);
    si0 = simulink.compiler.configureForDeployment(si0);

    % first simulate for one step
    si0 = si0.setModelParameter("StopTime", "0");
    sim(si0);

    simTimeAtLastExtInp = -inf; % invalid
    pVal = 1; % initialize
    wallClockTimeAtSimStart = nan; % invalid
    simTimesToWallClockTimesMap = dictionary;

    function extInpVals = locExternalInputsFcn(portId, simTime) %#ok<INUSD>

        % Record the elapsed wall clock time corresponding to current simTime
        % Note that currentSimulationPace = simTime/elapsedWallClockTime
        elapsedWallClockTime = seconds(toc(wallClockTimeAtSimStart));
        simTimesToWallClockTimesMap(simTime) = elapsedWallClockTime;

        % Get new results (yout) since the last call to this function
        if isfinite(simTimeAtLastExtInp)
            so = simulink.compiler.getSimulationOutput(mdl);
            yout = so.yout{1}.Values;
            idx = find(yout.Time >= simTimeAtLastExtInp);
            ydata = yout.Data(idx);
            tdata = yout.Time(idx);
            % output in [simTimeAtLastExtInp, simTime) should be 2*p
            if (tdata(1) ~= simTimeAtLastExtInp || any(ydata ~= 2*pVal))
                error("yout invalid");
            end
            % Toggle pVal, this should be reflected in the output collected
            % on the next call to this function.
            pVal = -pVal;
        end
        simTimeAtLastExtInp = simTime;

        % Provide input values until the next commInterval (Note that in this
        % example model sample time of the input port is 1)
        extInpVals = repmat(pVal, 1, commInterval);
        
        % Finally stop simulation if elapsed wall clock time exceeds the
        % specified timeout
        if elapsedWallClockTime > seconds(simTimeoutInSeconds)
            simulink.compiler.stopSimulation(mdl);
        end
    end

    % next simulate until specified timeout executing the postStepFcn at the
    % specified comm interval
    si = si0.setVariable("p",pVal);
    si = si.setModelParameter("StopTime", "inf");
    si = simulink.compiler.setExternalInputsFcn(si, @locExternalInputsFcn);

    wallClockTimeAtSimStart = tic;
    simTimesToWallClockTimesMap(0) = seconds(0);
    sim(si);
end
