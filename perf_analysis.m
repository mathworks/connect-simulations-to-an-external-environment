hAxes = axes(figure);
xlabel(hAxes,'Communication Interval');
ylabel(hAxes,'Simulation Pace ( = SimulationTime / WallClockTime )');
title(hAxes, ['Simulation Pace vs. Communication Interval', newline, '(pace measured after running the simulation for ~ a minute)']);
set(hAxes,'XScale','log','YScale','log'); grid(hAxes);
colOrder = colororder;

% Measeure the achiable simulation pace for these comm interval values.
commInterval = [1 2 5 10 25 50 100 250 500 1000];

% Method #1: Collect latest outputs and update parameters in PostStepFcn
pace1 = nan(1,numel(commInterval));
hLine1 = line(hAxes,commInterval, pace1);
set(hLine1, ...
    'Marker','x', ...
    'LineWidth',1, ...
    'Color',colOrder(1,:), ...
    'DisplayName','Using PostStepFcn');
for ici = 1:numel(commInterval)
    simTimesToWallClockTimesMap = using_post_step_fcn_callback(commInterval(ici));
    simTimes = keys(simTimesToWallClockTimesMap);
    clkTimes = values(simTimesToWallClockTimesMap);
    pace1(ici) = seconds(simTimes(end))/clkTimes(end);
    hLine1.YData(ici) = pace1(ici);
    drawnow;
end

% Method #2: Collect latest outputs and specify new input signal in ExternalInputsFcn
pace2 = nan(1,numel(commInterval));
hLine2 = line(hAxes,commInterval, pace2);
set(hLine2, ...
    'Marker','o', ...
    'LineWidth',1, ...
    'Color',colOrder(2,:), ...
    'DisplayName','Using ExternalInputsFcn');
for ici = 1:numel(commInterval)
    simTimesToWallClockTimesMap = using_ext_inps_fcn_callback(commInterval(ici));
    simTimes = keys(simTimesToWallClockTimesMap);
    clkTimes = values(simTimesToWallClockTimesMap);
    pace2(ici) = seconds(simTimes(end))/clkTimes(end);
    hLine2.YData(ici) = pace2(ici);
    drawnow;
end

legend(hAxes);