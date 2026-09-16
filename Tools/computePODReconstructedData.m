function computePODReconstructedData(Name,NumberClusters,belongs,parameters)

fprintf('Computation of local POD for the reconstructed %s: Started\n',Name)
load(sprintf("Output/%s/RData_%s_C%i.mat",parameters.DataName,Name,NumberClusters),"ReconstructedData")

%% Masked data
    Mdata = zeros(2*numel(belongs),size(ReconstructedData,2));
    Mdata([belongs;belongs],:) = ReconstructedData;

%% Compute POD
    manifold_coordinates = POD_manifold(Mdata,parameters);
    % --- Save
    save(sprintf("Output/%s/POD_%s_C%i.mat",parameters.DataName,Name,NumberClusters),'manifold_coordinates','-V7.3')
    disp(' --- Done.')
    
fprintf('Computation of local POD for the reconstructed %s: Ended\n',Name)
end