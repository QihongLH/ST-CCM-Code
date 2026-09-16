function cluster_energy_ratio = computeEnergyCluster(Data,mat_belongs,parameters,CONN)
% This function computes the energy per cluster.
% The inputs are:
%   - U,V: velocity fields
%   - parameters: get the flag to compute according to uniform/nonuniform
%   grid
%

U = Data.U;
V = Data.V;
if parameters.Dimension==3
    error('Not implemented for three-dimensional data yet.')
end
NbClusters = parameters.SubdomainParameters.NbSubdomains;

U2=U.^2;
V2=V.^2;

switch nargin    
    case 3
    % --- Compute total energy
        TotalEnergy_mean = sum(U2+V2,'all');
    
    % --- Energy per cluster
        cluster_energy_ratio = zeros(NbClusters,1);
        for cluster_idx=1:NbClusters
            % --- Element values
            Uprime2_c = U2; Uprime2_c(not(mat_belongs(:,cluster_idx)),:)=0;
            Vprime2_c = V2; Vprime2_c(not(mat_belongs(:,cluster_idx)),:)=0;
            % --- Compute energy
            cluster_energy_ratio(cluster_idx) = sum(Uprime2_c+Vprime2_c,'all')/TotalEnergy_mean;
        end

    otherwise 
        % elem = CONN.elem;
        % elem_area = CONN.elem_area;
        Weight = CONN.Weight;
        U_weighted = Weight*U;
        V_weighted = Weight*V;

        total_energy_history = sum( ( U_weighted.*U_weighted + V_weighted.*V_weighted ), 1);
        TotalEnergy_mean = mean(total_energy_history);
        
        % --- Energy per clusterm
            cluster_energy_ratio = zeros(NbClusters,1);
            for cluster_idx=1:NbClusters
                % --- Cluster flow fields
                Uc = U; Uc(not(mat_belongs(:,cluster_idx)),:)=0;
                Vc = V; Vc(not(mat_belongs(:,cluster_idx)),:)=0;
                % --- Weighted
                Uc_weighted = Weight*Uc;
                Vc_weighted = Weight*Vc;
                % --- Compute energy
                cluster_energy_history = sum( ( Uc_weighted.*Uc_weighted + Vc_weighted.*Vc_weighted ), 1);
                cluster_energy_ratio(cluster_idx) = mean(cluster_energy_history)/TotalEnergy_mean;
            end
end 

%% Test
if sum(cluster_energy_ratio) < 0.99
    error('Energy is missing!')
end

end 

