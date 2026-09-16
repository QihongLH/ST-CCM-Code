function computeAutocorrelationPOD(Name,NumberClusters,k,local_manifolds,parameters)

disp('Computation of autocorrelation: Started')

%% Autocorrelation data
FileName = sprintf("Output/%s/RPOD_Data_%s_C%i.mat",parameters.DataName,Name,NumberClusters);
if not(exist(FileName))
    fprintf(' --- Training data - %s ...\n',Name)
    % --- Load
    NbModes = chooseNbPODmodes(local_manifolds,parameters);   
    PODTimeModes = local_manifolds{k}.Gamma(:,1:NbModes);
    % --- Compute autocorrelation
    RPOD_Data = autocorrelation(PODTimeModes');
    % --- Save
    save(FileName,"RPOD_Data")
    disp(' --- Done.')
else
    disp(' --- Training data already done.')
end

%% Autocorrelation reconstructed data
    fprintf(' --- Reconstructed data - %s ...\n',Name)
    FileName = sprintf("Output/%s/RPOD_RData_%s_C%i.mat",parameters.DataName,Name,NumberClusters);
if not(exist(FileName))
    load(sprintf("Output/%s/POD_%s_C%i.mat",parameters.DataName,Name,NumberClusters),'manifold_coordinates')
    NbModes = chooseNbPODmodes(local_manifolds,parameters);   
    PODTimeModes = manifold_coordinates.Gamma(:,1:NbModes);
    % --- Compute autocorrelation
    RPOD_ReconstructedData = autocorrelation(PODTimeModes');
    % --- Save
    save(FileName,'RPOD_ReconstructedData')
    disp(' --- Done.')
    disp('Computation of autocorrelation: Ended')
else
    disp(' --- Reconstructed data already done.')
end
end

% ========
function R_Data=autocorrelation(Data)
% --- Parameters
    NumberTimeSteps = size(Data,2);
% --- Allocation
    R_Data = zeros(NumberTimeSteps,1);
% --- Loop over tau
for TauIdx=0:(NumberTimeSteps-1)
    % --- Fill the matrices
    Snap1 = Data(:,1:(end-TauIdx));
    Snap2 = Data(:,(1+TauIdx):end);
    SpatialIntegral = computeSpatialIntegral(Snap1,Snap2);
    TimeAverageQuantity = mean(SpatialIntegral);
    % --- Fill
    R_Data(TauIdx+1) = TimeAverageQuantity;
end

R_Data = R_Data/R_Data(1);
end

%=======================
function output = computeSpatialIntegral(u1,u2)
output = sum(u1.*u2,1);
end