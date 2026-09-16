function computePMCoordinates(Name,NumberClusters,parameters)

%% Load data
    load(sprintf("Output/%s/Mij_list_%s_C%i.mat",parameters.DataName,Name,NumberClusters))
    load(sprintf("Output/%s/ClusterBelongs_%s_C%i.mat",parameters.DataName,Name,NumberClusters))
    Nb = size(belongs,1)+NumberClusters;
    
% Reconstruct distance matrix
    % Reconstruct
    D2  = zeros(Nb,Nb);
    for p=1:size(Mij_list,1)
        IDXP = Mij_list(p,1);
        if IDXP>0
            [ii,jj]=v(IDXP);
            D2(ii,jj) = Mij_list(p,2); D2(jj,ii) = Mij_list(p,2);
        end
    end
    % save
    save(sprintf("Output/%s/D2_%s_C%i.mat",parameters.DataName,Name,NumberClusters),"D2",'-v7.3')
    disp("D2 computed!")

% Compute coordinates
    clear Listij
    clear Mij_list
   
    % Matrice of distances squared
    Ntot2 = size(D2,1);

    % Matrix of the Euclidean inner product B
    C = eye(Ntot2)-(1/(Ntot2))*ones(Ntot2,Ntot2);
    D2 = C*((-1/2)*D2)*C;
    % symmetrization in order to erase computation errors
    D2 = (1/2)*(D2+D2');

    clear C
    
    % Eigendecomposition of B (eigenvalues sorted)
    [V,lambda] = eig(D2);

    % Reorganization of data
    [~,lambda_indices] = sort(max(real(lambda)),"descend");
    V = V(:,lambda_indices);
    lambda = lambda(:,lambda_indices);
    lambda = lambda(lambda_indices,:);

    % Computation of Gamma
    Gamma = V*sqrt(lambda(:,1:2));

    % save
    save(sprintf("Output/%s/Coordinates_%s_C%i.mat",parameters.DataName,Name,NumberClusters),"Gamma","lambda")
    disp("Coordinates computed!")

