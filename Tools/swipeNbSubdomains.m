function swipeNbSubdomains(parameters)

%% Load and organize data
    [Data,~,CONN,parameters,X,Y] = loadorganizeData(parameters);
    plotPartitionedDomain = @parameters.plotPartitionedDomain;

%% Load the spatial manifold
    tmanifold_name = ffp('Data-SpatialManifold',parameters);
    if not(exist(tmanifold_name,'file'))
        error('Spatial manifold should be computed')
    else
        disp('Loading spatial manifold.')
        load(tmanifold_name,'tmanifold')
    end

%% Choose the dimensionality
    [tman_dim,parameters] = chooseISOMAPDimensionality(tmanifold,parameters);
    
%% Loop over the number of clusters
disp('--- Swipe over the number of subdomains. Begin.')
for CN=1:parameters.SubdomainParameters.MaxNbSubdomains
    parameters.SubdomainParameters.NbSubdomains = CN;
    fprintf(' %i',CN)
    % --- Clustering - Fuzzy kmeans
    DataToCluster = tmanifold.Gamma(:,1:tman_dim);
    [mat_belongs, centroids, overlapping_points,weights] = fuzzy_kmeanspp(DataToCluster,parameters.SubdomainParameters);
    % --- Reorder following energy content
    % ** Compute cluster energy ratio
    if strcmp(parameters.Grid, 'Nonuniform')
        cluster_energy_ratio = computeEnergyCluster(Data,mat_belongs,parameters,CONN);
    else
        cluster_energy_ratio = computeEnergyCluster(Data,mat_belongs,parameters);
    end 
    % cluster_energy_ratio = computeEnergyCluster(Data,CONN,mat_belongs,parameters);
    [cluster_energy_ratio,Val_idx] = sort(cluster_energy_ratio);
    % ** Reorder
    mat_belongs = mat_belongs(:,Val_idx);
    weights = weights(Val_idx,:);
    centroids = centroids(Val_idx,:);
    % --- Plot
    figure
    if strcmp(parameters.Grid, 'Nonuniform')
        plotPartitionedDomain(X,Y,mat_belongs,cluster_energy_ratio,overlapping_points,CONN)
    else
        plotPartitionedDomain(X,Y,mat_belongs,cluster_energy_ratio,overlapping_points)
    end 
    % plotPartitionedDomain(X,Y,CONN,mat_belongs,cluster_energy_ratio,overlapping_points)
    pause(0.5)
    print(sprintf('Output/%s/Figures/PartitionedDomain_P%i.png',parameters.DataName,CN),'-dpng','-r600')
    pause(0.5)
    close
    % --- Save
    save(ffp('Belongs',parameters),'mat_belongs','centroids','cluster_energy_ratio','overlapping_points','weights')
    fprintf('.')
    if mod(CN,10)==0,fprintf('\n'),end
end
disp('--- Swipe over the number of subdomains. End.')
