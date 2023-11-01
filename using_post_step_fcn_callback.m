function simTimesToWallClockTimesMap = using_post_step_fcn_callback( ...
    commInterval, ...
    simTimeoutInSeconds)
arguments
    commInterval {mustBePositive, mustBeInteger} = 1
    simTimeoutInSeconds {mustBePositive, mustBeInteger} = 60
end
    
    mdl = "param_times_two";

    si0 = Simulink.SimulationInput(mdl);
    si0 = simulink.compiler.configureForDeployment(si0);

    % first simulate for one step
    si0 = si0.setModelParameter("StopTime", "0");
    sim(si0);

    simTimeAtLastPostStep = -inf; % invalid
    pVal = 1; % initialize
    wallClockTimeAtSimStart = nan; % invalid
    simTimesToWallClockTimesMap = dictionary;

    function locPostStepFcn(simTime)

        % Record the elapsed wall clock time corresponding to current simTime
        % Note that currentSimulationPace = simTime/elapsedWallClockTime
        elapsedWallClockTime = seconds(toc(wallClockTimeAtSimStart));
        simTimesToWallClockTimesMap(simTime) = elapsedWallClockTime;

        % Get the results (yout) collected since the last call to this function
        so = simulink.compiler.getSimulationOutput(mdl);
        yout = so.yout{1}.Values;
        idx = find(yout.Time > simTimeAtLastPostStep);
        ydata = yout.Data(idx);
        tdata = yout.Time(idx);
        % output in (simTimeAtLastPostStep, simTime] should be 2*p
        if (tdata(end) ~= simTime || any(ydata ~= 2*pVal))
            error("yout invalid");
        end
        simTimeAtLastPostStep = simTime;
    
        % Toggle pVal, this should be reflected in the output collected on the
        % next call to this function.
        pVal = -pVal;
        slv = Simulink.Simulation.Variable("p", pVal);
        simulink.compiler.modifyParameters(mdl, slv);
        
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
    si = simulink.compiler.setPostStepFcn(si, @locPostStepFcn, "Decimation", commInterval);

    wallClockTimeAtSimStart = tic;
    simTimesToWallClockTimesMap(0) = seconds(0);
    sim(si);
end
