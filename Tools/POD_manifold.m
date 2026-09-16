function pod = POD_manifold(x,parameters)
% This function computes the POD modes of X.
% The first argument is the name. It is included to load the correct
% elem_area and elem data and use the correct inner product.
% These elements will be made adaptable to any data in the future.
% For now, fluidic pinball data is hard coded.
%
% Guy Y. Cornejo Maceda
% 2024-10-01
% gcornejo@ing.uc3m.es

    % --- Check the dimension of the data
    if isfield(parameters,'Dimension') % ** Update the parameter files
        Is3D = parameters.Dimension==3;
    else Is3D = false;
    end

%% Initialization
    n = size(x,1); % "Space"
    m = size(x,2); % Time^2
    % --- Remove mean value^d
    x = x - mean(x,2);
    % --- Define u and v
    if Is3D
        u = x(1:(n/3),:);
        v = x((n/3+1):(2*n/3),:);
        w = x((2*n/3+1):end,:);
    else
        u = x(1:(n/2),:);
        v = x((n/2+1):end,:);
    end

%% Autocorrelation matrix (temporal correlation)

switch parameters.Grid
    case 'Uniform'
        % --- Correlation matrix
        if Is3D
            R = ( (u)'*u + (v)'*v + (w)'*w )/m;
        else
            R = ( (u)'*u + (v)'*v )/m;
        end
        
    case 'Nonuniform'
        load(ffp('Data',parameters),'GridArea','GridElem')
        % --- Other method
        N_nodes = size(u,1);
        N_tri = size(GridElem,1);
        A = zeros(N_nodes, 1); % Area weights for each node

        for i = 1:N_tri
            % Get node indices for the triangle
            n1 = GridElem(i,1);
            n2 = GridElem(i,2);
            n3 = GridElem(i,3);
            
            % Distribute the area to the nodes (lumped mass approximation)
            A(n1) = A(n1) + GridArea(i) / 3;
            A(n2) = A(n2) + GridArea(i) / 3;
            A(n3) = A(n3) + GridArea(i) / 3;
        end
        % Normalize the Data with Weights
        % Apply the weight matrix W = diag(A)
        W = diag(A);
        
        % Compute the weighted snapshot matrix
        Wblock = [sqrt(W),0*sqrt(W)
                  0*sqrt(W),sqrt(W)];
        x_weighted = Wblock * x;
        
        % Compute the Temporal Correlation Matrix with Weighting
        R = (1/m) * (x_weighted' * x_weighted); % (m x m) matrix
end 
    %% Eigendecomposition
    [Phi_t,D] = eig(R);
    [lambda,idx] = sort(real(diag(D)),'descend'); % Sort Eigenvalues in descending order
    Phi_t = real(Phi_t(:,idx)); % Reorder eigenvectors accordingly

    % Spatial modes
    Phi_x = real((x * Phi_t)./ transpose(sqrt(m*lambda)));

    % Temporal modes
    a = real(Phi_t * diag(sqrt(lambda*m)));

    %% Output
    pod.Phi = Phi_x;    % Modes
    pod.S = lambda;     % Eigenvalues
    pod.Gamma = a;      % Low-dimensional embedding coordinates
end 

