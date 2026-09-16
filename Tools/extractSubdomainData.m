function [ClusterName,ClusterData] = extractSubdomainData(U,V,mat_belongs,k)
    ClusterName = sprintf('Subdomain%i',k);
    % --- Extract data
    U_cluster = U(mat_belongs(:,k),:);
    V_cluster = V(mat_belongs(:,k),:);
    ClusterData = [U_cluster;V_cluster];