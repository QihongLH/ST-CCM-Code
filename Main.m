% This script runs the whole ST-CNM analysis from snapshot data.
% The data needs to be formatted.
% Two examples for structured (FP_Data.m) and unstructured (Jet_Data.m)
% data are given.

% Qihong L. Li-Hu
% Guy Y. Cornejo Maceda
% 2025-12-01
% qihonglorena.li@uc3m.es
% gcornejo@ing.uc3m.es

%% 0. Define parameter file
% ** All the parameters are define in the parameter file.
% ** Set the parameters before calling the function.
    % --- Load the parameter file
    parameters = set_FP_parameters();
    Initialization;

%% 1. Kinematic spatial partitioning
    parameters = KinematicSpatialPartitioning(parameters);

%% 2. Local Markov models
    LocalMarkovModels(parameters)