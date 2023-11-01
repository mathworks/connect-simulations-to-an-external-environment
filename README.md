Example showing two methods to connect a deployed simulation with an external environment using
callbacks. Restricting the callbacks to only run at communication steps reduces overhead and
improves performance.

The first method uses PostSteFcn callback to get the latest simulation results (response) and update
parameter values (stimuli).

The second method uses ExternalInputsFcn to get the latest simulation results (response) and specify
new input signal values (stimuli)

The first method is easier to implement and understand but limits the stimuli to be constant between
communication step. The second method is more powerful because the input signal between
communication steps can be time series

![alt text](./SimPaceVsCommInterval.svg "SimPaceVsCommInterval")
