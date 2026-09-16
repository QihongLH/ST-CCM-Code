function parameters=KinematicSpatialPartitioning(parameters)
% This function loads the snapshot data and partitions the domain with
% ISOMAP.

%% 1. Compute the spatial manifold
    [Data,Grid,CONN,parameters] = loadorganizeData(parameters);
    computeSpatialManifold(Data,Grid,CONN,parameters);

%% 2. Perform clustering over a range
    swipeNbSubdomains(parameters)

%% 3. Compute optimal number of clusters
% ** The optimal number of clusters is computed with the Two-Line Fit
% ** method.
    parameters=computeOptimalNbSubdomains(parameters);