function parameters=partitionDomain(parameters)
% This function partitions the subdomains based on the parameters.

%% 1. Load and organize data
    [Data,Grid,CONN,parameters] = loadorganizeData(parameters);

%% 2. Compute spatial manifold
    computeSpatialManifold(Data,Grid,CONN,parameters);

%% 3. Cluster the spatial manifold
    [mat_belongs,centroids,...
     cluster_energy_ratio,...
     overlapping_points,...
     weights,...
     parameters] = extractSubdomains(Data,CONN,parameters);

%% 4. Save
    save(ffp('Belongs',parameters),'mat_belongs','centroids','cluster_energy_ratio','overlapping_points','weights')

% --- Print
disp('Domain partitioning done!')