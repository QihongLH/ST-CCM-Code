% This script initiates the paths and folders for ST-CNM

%% Paths
    addpath('Tools')
    
%% Output folder
    of = ffp('Output_folder',parameters);
    ofigf = ffp('OutputFig_folder',parameters);
    if not(exist(of,'dir')), mkdir(of),end
    if not(exist(ofigf,'dir')), mkdir(ofigf),end