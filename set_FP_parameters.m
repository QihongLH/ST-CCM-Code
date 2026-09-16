function parameters = set_FP_parameters()
% --- This function defines the parameters for the fluidic pinball.
    parameters.DataName = 'FP_Data';
    parameters.Grid = 'Nonuniform';
    parameters.plotPartitionedDomain = @plot_FP_PartitionedDomain;
% --- Subdomain parameters
    SubdomainParameters.Method = 'SpatialISOMAP_FuzzyKM';
    SubdomainParameters.NbSubdomains = NaN;
    SubdomainParameters.MaxNbSubdomains=50;
    SubdomainParameters.M = 1; % ** Fuzzy k-means parameter (1: No overlap)
    SubdomainParameters.Tr = 0.25; % ** Overlapping partitioning parameter
    SubdomainParameters.DataType = 'Vorticity'; % ** Velocity_fluct, Velocity, Vorticity
    SubdomainParameters.SpatialISOMAP.ke=10;
    SubdomainParameters.NbReplicates = 100;
    SubdomainParameters.MaxIter = 100;
    % --- Spatial ISOMAP parameters
    SubdomainParameters.SpatialISOMAP.NbCoordinates = 'user_defined';
% --- Subsequence parameters (snapshot clustering)
    SubsequenceParameters.POD.NbModes = 'user_defined';
    SubsequenceParameters.MaxNbSubsequences = 50;
% --- Definition
    parameters.SubdomainParameters = SubdomainParameters;
    parameters.SubsequenceParameters = SubsequenceParameters;
