function computeDistanceMatrix_local(Name,NumberClusters,k,local_manifolds,parameters)

%% Preprocess data
    NbModes = chooseNbPODmodes(local_manifolds,parameters);   
    PODTemporalModes = local_manifolds{k}.Gamma(:,1:NbModes);

%% Clustering    
    load(sprintf("Output/%s/ClusterBelongs_%s_C%i.mat",parameters.DataName,Name,NumberClusters),'c')
   
%% Proximity map
    ca = [c;PODTemporalModes];
    Nb = size(ca,1);
    Listij = zeros(Nb*(Nb-1)/2,3);
    cmpt = 1;
    for p=2:Nb
        for q=1:(p-1)
            idx = u(q,p);
                Listij(cmpt,:)=[idx,q,p];
                cmpt = cmpt+1;
        end
    end
    
% Compute distance
    Mij_list = -1*ones(size(Listij,1),2);
    for p=1:size(Listij,1)
        idx = Listij(p,1);
        labelq = Listij(p,2);
        labelp = Listij(p,3);
        Dist2 = sum((ca(labelq,:)-ca(labelp,:)).^2);
        Mij_list(p,:)=[idx,Dist2];
    end
    
% save
    save(sprintf("Output/%s/Mij_list_%s_C%i.mat",parameters.DataName,Name,NumberClusters),"Mij_list",'-v7.3')
    disp("Distance computed!")

