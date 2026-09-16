function [mat_belongs,centroids,overlapping_points,weights] = fuzzy_kmeanspp(DataMatrix,SubdomainParameters)
%% Parameters
    k = SubdomainParameters.NbSubdomains;
    M = SubdomainParameters.M;
    Tr = SubdomainParameters.Tr;
    Npoints = size(DataMatrix,1); 
    mat_belongs = zeros(Npoints,k);

    % --- Step 1: K-means++ Initialization
    [belongs,initCenters,~,~] = kmeans(DataMatrix, k, "Replicates",SubdomainParameters.NbReplicates,"MaxIter",SubdomainParameters.MaxIter);

    % --- Step 2: Run FCM with these initial centers
    if M <= 1
        centroids = initCenters;
        weights_full = zeros(k,Npoints);
        for cluster_idx = 1:k
            weights_full(cluster_idx,belongs==cluster_idx) = 1;
        end
    else
        options = fcmOptions(NumClusters=k,Exponent=M,Verbose=false,ClusterCenters=initCenters);
        [centroids, weights_full] = fcm(DataMatrix, options);
    end

    % --- Step 3: Identify overlapping points
    % ** The "Tr" parameter defines a threshold for the number of clusters.
    % ** For each point, the weights are cumulatively summed.
    % ** The x clusters with largest weights are chosen such as the sum is
    % ** greater than the Tr.
    [weights_full_sorted,order_indices_table] = sort(weights_full,1,'descend');
    wf_sum = cumsum(weights_full_sorted,1);
    NbClustersPerPoint = 1+sum(wf_sum < Tr,1);
    NbClustersPerPoint(NbClustersPerPoint>k)=k; % To compensate numerical approximations that lead to wf_sum>1.

    % --- Step 4: belongs_mat
    for i = 1:Npoints
        index = 1:NbClustersPerPoint(i);
        mat_belongs(i,order_indices_table(index,i)) = 1;
    end
    mat_belongs = logical(mat_belongs);

    % --- Step 5: Weights
    partial_w=weights_full.*mat_belongs';
    sum_partial_w = sum(partial_w,1);
    weights = partial_w./sum_partial_w;

    aux=1:Npoints;
    overlapping_points = aux(NbClustersPerPoint>1);
    % ----------------------------------------

end 