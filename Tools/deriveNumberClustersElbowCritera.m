function NC=deriveNumberClustersElbowCritera(Data,Name,k,local_manifolds,parameters)

ClusterDataName = sprintf("Output/%s/AllClusterBelongs_%s.mat",parameters.DataName,Name);

%%
if not(exist(ClusterDataName,'file'))
    [NbModes,parameters] = chooseNbPODmodes(local_manifolds,parameters);   
    PODTemporalModes = local_manifolds{k}.Gamma(:,1:NbModes);
    % ** Loop over the number of clusters
    NbClusters_list = 1:parameters.SubsequenceParameters.MaxNbSubsequences;
    BelongsStruct = cell(numel(NbClusters_list),1);
    for kit=NbClusters_list
        fprintf('Clustering with %i clusters.\n',kit)
        % --- Clustering
        [belongs,c] = kmeans(PODTemporalModes, kit, "Replicates",100,"MaxIter",100);
        BelongsStruct{kit}.belongs = belongs;
        BelongsStruct{kit}.c = c;
    end
    disp('All clustering done!')

    % ** Compute explained variance
    disp('Compute explained variance.')
    Centroid_1 = mean(PODTemporalModes,1);
    TotalIntraClusterVariance_1 = sum((PODTemporalModes - Centroid_1).^2,'all');
    % ---
    WCSS = zeros(numel(NbClusters_list),1);
    ExplainedVariance_k = zeros(numel(NbClusters_list),1);
    for p=1:numel(NbClusters_list)
        WCSS_k = zeros(NbClusters_list(p),1);
        for q=1:NbClusters_list(p)
            Centroid = BelongsStruct{p}.c(q,:);
            ClusterPoints = local_manifolds{k}.Gamma(logical(BelongsStruct{p}.belongs==q),1:NbModes);
            WCSS_k(q) = sum((ClusterPoints-Centroid).^2,"all");
        end
        WCSS(p) = sum(WCSS_k);
        ExplainedVariance_k(p) = (1-WCSS(p)/TotalIntraClusterVariance_1)*100;
    end

    % ** Two-line fit criterion
    disp('Compute two-line fit method.')
    TLF_Error = NaN(numel(NbClusters_list),1);
    TLF_MeanR2 = NaN(numel(TLF_Error),1);
    for p=NbClusters_list
        % --- Cut data in half
        x1 = NbClusters_list(1:p);
        y1 = ExplainedVariance_k(1:p)';
        x2 = NbClusters_list(p:end);
        y2 = ExplainedVariance_k(p:end)';
        % --- Fit
        [p1,S1] = polyfit(x1,y1,1);
        [p2,S2] = polyfit(x2,y2,1);
        % --- R2
        TLF_MeanR2(p) = (S1.rsquared + S2.rsquared)/2;
        % --- Error
        y1_fit = polyval(p1,x1);
        y2_fit = polyval(p2,x2);
        TLF_Error(p) = sum(abs(y1_fit-y1))+sum(abs(y2_fit-y2)); % Absolute value or not?
    end

    % ** Choose optimal number of clusters
    TLF_Criterion = TLF_MeanR2./TLF_Error;
    [~,NC] = max(TLF_Criterion);

    % ** Save
    c = BelongsStruct{NC}.c;
    save(ClusterDataName,"BelongsStruct","TLF_Criterion","ExplainedVariance_k","NbClusters_list","NC","c")
else
    load(ClusterDataName,"BelongsStruct","NC","c")
end

%% Do the clusterin
    belongs = BelongsStruct{NC}.belongs;
        % --- Centroids
            NbFeatures = size(Data,1);

    Centroids = zeros(NC,NbFeatures); 
    for p=1:NC
        features_p = Data(:,belongs==p);
        Centroids(p,:) = mean(features_p,2);
    end
 % --- Save clusters
    CBName = sprintf("Output/%s/ClusterBelongs_%s_C%i.mat",parameters.DataName,Name,NC);
    save(CBName,"belongs","Centroids","c")

disp("Clustering done!")
