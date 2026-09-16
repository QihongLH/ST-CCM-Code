function [mat_belongs,centroids,cluster_energy_ratio,overlapping_points,weights,parameters] = extractSubdomains(Data,CONN,parameters)

%% Load the spatial manifold
    tmanifold_name = ffp('Data-SpatialManifold',parameters);
    if not(exist(tmanifold_name,'file'))
        error('Spatial manifold should be computed')
    else
        disp('Loading the spatial manifold.')
        load(tmanifold_name,'tmanifold')
    end

%% Choose the dimensionality
    [tman_dim,parameters] = chooseISOMAPDimensionality(tmanifold,parameters);

%% Clustering - Fuzzy kmeans
    DataToCluster = tmanifold.Gamma(:,1:tman_dim);
    [mat_belongs, centroids, overlapping_points,weights] = fuzzy_kmeanspp(DataToCluster,parameters.SubdomainParameters);

%% Reorder following energy content
    % --- Compute cluster energy ratio
    cluster_energy_ratio = computeEnergyCluster(Data,CONN,mat_belongs,parameters);
    [cluster_energy_ratio,Val_idx] = sort(cluster_energy_ratio);
    % --- Reorder
    mat_belongs = mat_belongs(:,Val_idx);
    weights = weights(Val_idx,:);
    centroids = centroids(Val_idx,:); 