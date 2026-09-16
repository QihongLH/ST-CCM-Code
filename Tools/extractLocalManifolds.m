function local_manifolds = extractLocalManifolds(U,V, ...
                                                  mat_belongs, ...
                                                  parameters)
% This function extracts the local manifolds of a flow fields.
% The data must be clustered beforehand.
% Description of the arguments:
%    - data (NxM) matrix: flowfield data. N number of points per snapshot,
%    M number of time steps.
%    - belong (N) vector: affiliation of each point.
%    - manifold_type (string): ISOMAP-kNN or ...
%    - Nb_cluster integer: Number of local manifolds to extract. 0 means
%    all manifolds. This option is done alleviate the computation if
%    needed.
% 
% Guy Y. Cornejo Maceda
% 2024-09-291
% gcornejo@ing.uc3m.es

%% Initialization
addpath("Tools\")

%% Parameters
    NbClusters = size(mat_belongs,2);

%% Allocation and preprocessing
    local_manifolds = cell(size(mat_belongs,2),1);
    U = double(U);
    V = double(V);

%% Loop over clusters
for cluster_idx=1:NbClusters
    tic
    var_plot = logical(mat_belongs(:,cluster_idx));
    % --- Build data input for the manifold learner
    Uc = 0*U; Uc(var_plot,:) = U(var_plot,:);
    Vc = 0*V; Vc(var_plot,:) = V(var_plot,:);
    input_ml = [Uc;Vc];
    % --- Encode
    manifold_coordinates = POD_manifold(input_ml,parameters);
    % --- Store
    manifold_coordinates.cluster_points = mat_belongs(:,cluster_idx);
    local_manifolds{cluster_idx} = manifold_coordinates;
    fprintf(' Manifold for cluster %i: Done in %.2f \n',cluster_idx,toc)    
end

end 
