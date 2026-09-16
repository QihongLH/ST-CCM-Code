function sampleTrajectory(Name,NumberClusters,MaxTime,parameters)

%% Load
    load(sprintf("Output/%s/ClusterBelongs_%s_C%i.mat",parameters.DataName,Name,NumberClusters),"belongs")
    load(sprintf("Output/%s/TrPrMat_%s_C%i.mat",parameters.DataName,Name,NumberClusters),"TrPrMat")
    load(sprintf("Output/%s/TrTiMat_%s_C%i.mat",parameters.DataName,Name,NumberClusters),"TrTiMat")
    Order = 1;

%% Sample trajectory
% --- Initialization
StartingTime = 0;
CurrentCluster = belongs(1);
Trajectory= [StartingTime,CurrentCluster];
TotalTime = StartingTime;
switch Order
    case 1
        % --- Sampling
        while TotalTime<MaxTime
            % --- Compute transition
            NextCluster = discretesample(TrPrMat(CurrentCluster,:),1);
            NextTime = Trajectory(end,1) + TrTiMat(CurrentCluster,NextCluster);
            % --- Add trajectory
            Trajectory = [Trajectory;NextTime,NextCluster];
            % --- Update values
            CurrentCluster = NextCluster;
            TotalTime = Trajectory(end,1);
        end
        % --- Save
        save(sprintf("Output/%s/Traj_%s_C%i.mat",parameters.DataName,Name,NumberClusters),"Trajectory")
    case 2
        % --- Next cluster
        NextCluster = discretesample(TrPrMat(CurrentCluster,:),1);
        NextTime = Trajectory(end,1) + TrTiMat(CurrentCluster,NextCluster);
        % --- Add trajectory
        Trajectory = [Trajectory;NextTime,NextCluster];
        % --- Update values
        CurrentCluster_MinusOne = CurrentCluster;
        CurrentCluster = NextCluster;
        TotalTime = Trajectory(end,1);
        % --- Sampling
        while TotalTime<MaxTime
            % --- Compute transition
            Proba = squeeze(TrPrMat2(:,CurrentCluster,CurrentCluster_MinusOne));
            NextCluster = discretesample(Proba,1);
            NextTime = Trajectory(end,1) + TrTiMat(CurrentCluster,NextCluster);
            % --- Add trajectory
            Trajectory = [Trajectory;NextTime,NextCluster];
            % --- Update values
            CurrentCluster_MinusOne = CurrentCluster;
            CurrentCluster = NextCluster;
            TotalTime = Trajectory(end,1);
        end
        % --- Save
        save(sprintf("Output/%s/Traj_O%i_%s_C%i.mat",parameters.DataName,Order,Name,NumberClusters),"Trajectory")
    otherwise
        error('Wrong Order.')
end

