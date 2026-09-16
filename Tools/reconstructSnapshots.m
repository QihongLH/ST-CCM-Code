function reconstructSnapshots(Data,Name,NumberClusters,MaxTime,Fs,parameters)
    % Order = 1;
    load(sprintf("Output/%s/Traj_%s_C%i.mat",parameters.DataName,Name,NumberClusters),"Trajectory")
    load(sprintf("Output/%s/ClusterBelongs_%s_C%i.mat",parameters.DataName,Name,NumberClusters),"Centroids")
    Centroids = Centroids';

%% Allocation
    ReconstructedData = 0*Data;

%% Interpolation
% --- Initialization
CurrentTime = Trajectory(1,1);
SnapIdx = 1;

% --- While loop over time
while CurrentTime<MaxTime-1e-6
    % --- Index of the current cluster in the trajectory
    ClusterTrajIdx = find((Trajectory(:,1)-CurrentTime)>0,1)-1;
    % --- Cluster
    CurrentCluster = Trajectory(ClusterTrajIdx,2);
    NextCluster = Trajectory(ClusterTrajIdx+1,2);
    % --- Coefficient
    tn = Trajectory(ClusterTrajIdx,1);
    tnplusone = Trajectory(ClusterTrajIdx+1,1);
    alph = (tnplusone-CurrentTime)/(tnplusone-tn);
    % --- Interpolation
    InterpolatedSnapshot = alph * Centroids(:,CurrentCluster)' + ...
                            (1-alph) * Centroids(:,NextCluster)';
    % --- Fill
    ReconstructedData(:,SnapIdx) = InterpolatedSnapshot;
    % --- Update
    CurrentTime = CurrentTime + 1/Fs;
    SnapIdx = SnapIdx+1;
end

%% Save
    save(sprintf("Output/%s/RData_%s_C%i.mat",parameters.DataName,Name,NumberClusters),"ReconstructedData")
    
