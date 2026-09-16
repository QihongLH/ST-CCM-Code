function LocalMarkovModels(parameters)

%% Optimal number of clusters (TLF criterion)
    if isnan(parameters.SubdomainParameters.NbSubdomains)
        parameters=computeOptimalNbSubdomains(parameters);
    end
    NbSubdomains = parameters.SubdomainParameters.NbSubdomains;

%% Load data
    load(ffp('Belongs',parameters),'mat_belongs')
    load(ffp('Data',parameters),'U','V','Fs')
    MaxTime = size(U,2)/Fs;

%% Compute POD modes for each subdomain
    local_manifolds = computeLocalManifolds(parameters);
    % --- Choose number of modes for the clustering step
    [~,parameters] = chooseNbPODmodes(local_manifolds,parameters);   

%% Optimize number of clusters for each subdomain
TLF_NumberClusters = zeros(NbSubdomains,1);
for k=1:NbSubdomains
    [ClusterName,ClusterData] = extractSubdomainData(U,V,mat_belongs,k);
    NC=deriveNumberClustersElbowCritera(ClusterData,ClusterName,k,local_manifolds,parameters);
    TLF_NumberClusters(k)=NC;
end

%% Compute local Markov model
for k = 1:NbSubdomains
    NumberClusters=TLF_NumberClusters(k);
    [ClusterName,ClusterData] = extractSubdomainData(U,V,mat_belongs,k);
    % --- Cluster the data
    clusterDynamics_local(ClusterData,ClusterName,NumberClusters,k,local_manifolds,parameters);
    % --- Transition matrices
    computeTransitionMatrices(ClusterName,NumberClusters,Fs,parameters);  
    % --- Compute distance matrix
    computeDistanceMatrix_local(ClusterName,NumberClusters,k,local_manifolds,parameters);
    % --- Compute coordinates in the proximity map
    computePMCoordinates(ClusterName,NumberClusters,parameters);
    % --- Export transition matrices
    exportTransitionMatrices(ClusterName,NumberClusters,parameters);
    % ---  Export network
    exportMapNetwork(ClusterData,ClusterName,NumberClusters,parameters);
end

%% Reconstruct dynamics
for k = 1:NbSubdomains
    NumberClusters=TLF_NumberClusters(k);
    [ClusterName,ClusterData] = extractSubdomainData(U,V,mat_belongs,k);
    % --- Sample a trajectory
    sampleTrajectory(ClusterName,NumberClusters,MaxTime,parameters);
    % --- Interpolate trajectory
    reconstructSnapshots(ClusterData,ClusterName,NumberClusters,MaxTime,Fs,parameters);
    % --- Compute
    computePODReconstructedData(ClusterName,NumberClusters,mat_belongs(:,k),parameters);
    % --- Compute autocorrelation function
    computeAutocorrelationPOD(ClusterName,NumberClusters,k,local_manifolds,parameters)
end

%% First zeros
Time = 0:(1/Fs):(MaxTime-1/Fs);
disp('---')
for k=1:NbSubdomains
    NumberClusters=TLF_NumberClusters(k);
    ClusterName = sprintf('Subdomain%i',k);
    load(sprintf("Output/%s/RPOD_Data_%s_C%i.mat",parameters.DataName,ClusterName,NumberClusters),'RPOD_Data')
    load(sprintf("Output/%s/RPOD_RData_%s_C%i.mat",parameters.DataName,ClusterName,NumberClusters),'RPOD_ReconstructedData')
    % --- Original data
    for qq=1:numel(RPOD_ReconstructedData)
        val0 = RPOD_Data(qq+1);
        if val0<0
            ZeroIdxTime0 = qq;
            alphacoefficient0 = RPOD_Data(qq)/(RPOD_Data(qq)-RPOD_Data(qq+1));
            break
        end
    end
    FirstZeroTime0 = Time(ZeroIdxTime0);
    % --- Reconstructed data
    for qq=1:numel(RPOD_ReconstructedData)
        val = RPOD_ReconstructedData(qq+1);
        if val<0
            ZeroIdxTime = qq;
            alphacoefficient = RPOD_ReconstructedData(qq)/(RPOD_ReconstructedData(qq)-RPOD_ReconstructedData(qq+1));
            break
        end
    end
    FirstZeroTime = Time(ZeroIdxTime);
    % --- Print
    fprintf('  Dominant period for domain %i: \n',k)
    fprintf('     ** Original data:      T=%.02f\n',4*(FirstZeroTime0+alphacoefficient0/Fs))
    fprintf('     ** Reconstructed data: T=%.02f\n',4*(FirstZeroTime+alphacoefficient/Fs))
    % --- Plot
    figure
    plot(Time,RPOD_Data,'k-')
    hold on
    plot(Time,RPOD_ReconstructedData,'r--')
    legend('Data','Reconstruction')
    xlabel('Time','Interpreter','latex')
    ylabel('Autocorrelation','Interpreter','latex')
    title(sprintf('Subdomain %i',k))
    print(sprintf('Output/%s/Figures/AF_Subdomain%i.png',parameters.DataName,k),'-dpng','-r600')
    pause(0.5)
    close
end
disp('---')    
  