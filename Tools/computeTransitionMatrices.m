function computeTransitionMatrices(Name,NumberClusters,Fs,parameters)

%% Load
    load(sprintf("Output/%s/ClusterBelongs_%s_C%i.mat",parameters.DataName,Name,NumberClusters),"belongs","c","Centroids")
   
%% Probability transition matrix
% --- Allocate
    TrPrMat = zeros(NumberClusters,NumberClusters);
    Nj = zeros(NumberClusters,1);
% --- Fill the transition matrix
    for p=1:(numel(belongs)-1)
        TrPrMat(belongs(p),belongs(p+1)) = TrPrMat(belongs(p),belongs(p+1))+1;
        % --- Count number of leaving snapshots
        if belongs(p+1)~=belongs(p)
            Nj(belongs(p)) = Nj(belongs(p))+1;
        end
    end
% --- Normalize transition matrix
    for p=1:NumberClusters
        TrPrMat(p,:) = TrPrMat(p,:)/Nj(p);
        % --- Put all diagonals to 0
        TrPrMat(p,p) = 0;
    end
% --- Sort the clusters
    CycleDetectOrder = ComputeCycleDetectOrder(TrPrMat);
    NewMatrixOrder = CycleDetectOrder;
    % NewMatrixOrder = orderTransitionProbabilityMatrix(TrPrMat);
    TrPrMat = TrPrMat(NewMatrixOrder,NewMatrixOrder);
% --- Old to new function
    One2N = 1:NumberClusters;
    NewOrder= NewMatrixOrder;
    Old2New = One2N;
    Old2New(NewOrder) = One2N;

%% Reorder clusters
    % --- Reorder
    c = c(NewMatrixOrder,:);
    Centroids = Centroids(NewMatrixOrder,:);
    belongs = Old2New(belongs); belongs=belongs(:);
    % --- Save
    save(sprintf("Output/%s/ClusterBelongs_%s_C%i.mat",parameters.DataName,Name,NumberClusters),"belongs","c","Centroids")

%% Second order probability transition matrix
%     % --- Allocate
%     TrPrMat2 = zeros(NumberClusters,NumberClusters,NumberClusters); % 1:i-2; 2:i-1; 3:i
% % --- Fill the transition matrix
%     for l=1:NumberClusters
%         for k=1:NumberClusters
%             for j=1:NumberClusters
%             TrPrMat2(l,k,j) = TrPrMat(j,k) * TrPrMat(k,l);
%             end
%         end
%     end

%% Extract the transition time sequence
TrajCluster = belongs(1);
CurrentTime = 0;
Cluster_tn = [TrajCluster,CurrentTime];
for p=1:numel(belongs)
    CurrentCluster = belongs(p);
    IsStillInTheCluster = CurrentCluster==TrajCluster;
    if not(IsStillInTheCluster)
        Cluster_tn = [Cluster_tn;CurrentCluster,CurrentTime];
        TrajCluster = CurrentCluster;
    end
    CurrentTime = CurrentTime + 1/Fs;
end

%% Residence time
Cluster_ResidenceTime = zeros(size(Cluster_tn,1)-1,2);
Cluster_ResidenceTime(:,1) = Cluster_tn(1:end-1,1);
Cluster_ResidenceTime(:,2) = diff(Cluster_tn(:,2));
    % --- Remove the first partial residence
Cluster_ResidenceTime(1,:) = [];

%% Transition time
TrTiMat = zeros(NumberClusters,NumberClusters);
TransitionFrequencyMatrix = zeros(NumberClusters,NumberClusters);
% --- Fill the transition matrix
    for p=1:(size(Cluster_ResidenceTime,1)-1)
        StartingCluster = Cluster_ResidenceTime(p,1);
        EndingCluster = Cluster_ResidenceTime(p+1,1);
        TransitionTime = (Cluster_ResidenceTime(p,2) + Cluster_ResidenceTime(p+1,2))/2;
        TrTiMat(StartingCluster,EndingCluster) = TrTiMat(StartingCluster,EndingCluster)+TransitionTime;
        TransitionFrequencyMatrix(StartingCluster,EndingCluster) = TransitionFrequencyMatrix(StartingCluster,EndingCluster) +1; 
    end
    TransitionFrequencyMatrix(TransitionFrequencyMatrix==0)=1;
TrTiMat = TrTiMat./TransitionFrequencyMatrix;

%% Save
    save(sprintf("Output/%s/TrPrMat_%s_C%i.mat",parameters.DataName,Name,NumberClusters),"TrPrMat")
    % save(sprintf("Output/%s/TrPrMat2_%s_C%i.mat",Name,NumberClusters),"TrPrMat2")
    save(sprintf("Output/%s/TrTiMat_%s_C%i.mat",parameters.DataName,Name,NumberClusters),"TrTiMat")

