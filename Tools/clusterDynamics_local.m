function clusterDynamics_local(Data,Name,NbClusters,k,local_manifolds,parameters)

%% Preprocess data
    NbModes = chooseNbPODmodes(local_manifolds,parameters);   
    PODTemporalModes = local_manifolds{k}.Gamma(:,1:NbModes);
    NbFeatures = size(Data,1);

%% Clustering    
% --- Clustering
    [belongs,c] = kmeans(PODTemporalModes, NbClusters, "Replicates",100,"MaxIter",100);
% --- Centroids
    Centroids = zeros(NbClusters,NbFeatures);
    for p=1:NbClusters
        features_p = Data(:,belongs==p);
        Centroids(p,:) = mean(features_p,2);
    end
% --- Save clusters
    save(sprintf("Output/%s/ClusterBelongs_%s_C%i.mat",...
            parameters.DataName,Name,NbClusters),...
                                "belongs","Centroids","c")

disp("Clustering done!")
