function ISOMAP = computeISOMAPSpatialManifold(DataMatrix,ke)
% This function is built based on the Encoding.m script of of the article 
% "Actuation manifold from snapshots data" from Luigi Marra et al. 2024 JFM
% The script has been modified.
% The description of the original function is detailed below.
%
% Guy Y. Cornejo Maceda
% 2024-09-29
% gcornejo@ing.uc3m.es

% =============================================================================
% Description: Code of the article "Actuation manifold from snapshots data"
% Authors: Luigi Marra, Guy Y. Cornejo Maceda, Andrea Meilán-Vila, Vanesa Guerrero, 
% Salma Rashwan, Bernd R. Noack, Stefano Discetti, and Andrea Ianiro.
% DOI: To be received
% Dataset DOI: To be received
% GitHub: https://github.com/Lmarra1/Actuation-manifold-from-snapshot-data.git
% Description: 
% This script performs ISOMAP dimensionality reduction on a 
% dataset of snapshots of the fluidic pinball with control.
% =============================================================================
%
%
% Dataset and Variables Description:
% -----------------------------------------------------------------------------
% 1. **Grids (X_new and Y_new)**:
%    - X_new and Y_new are meshgrid matrices defining a structured grid. 
%    - The grids have a spacing of dx = 0.05 and dy = 0.05, providing the 
%      coordinates for interpolating snapshots.
%
% 2. **Snapshots**:
%    - Snapshots are interpolated on the structured grid defined by X_new and Y_new.
%    - Snapshots are stored in matrices Snap_u (u-component) and Snap_v (v-component).
%    - The snapshots are compiled into a single matrix U. Each column of U 
%      represents a snapshot with the velocity components u and v concatenated 
%      for every point on the grid.
%
% 3. **Actuation Laws (Matrix b)**:
%    - Matrix b contains the actuation laws used in the simulation. Each row 
%      corresponds to a different cylinder rotation speed: front, top, and bottom.
%    - The actuation laws include all combinations of speeds ranging from -3 to 
%      3 with a step size of 1.
%    - For each actuation law, 20 snapshots are recorded after a transient period 
%      (800 c.u. from the start of the simulation) with 
%      a time step of 1 c.u.
% -----------------------------------------------------------------------------
% =============================================================================

%% Snapshots matrix
% **                        TIME
% **                 _________________
% **                 |
% **                S|
% **                P|
% ** data_matrix =  A|
% **                C|
% **                E|
% **                 |
% **
% ## The space dimension includes u and v components.
% ## Different sets of data should be appended 

%% Compute distance matrix
    DataMatrix = transpose(DataMatrix);
    MMt = transpose(DataMatrix)*DataMatrix;
    vMMt = repmat(diag(MMt),1,size(DataMatrix,2));
    hMMt = transpose(vMMt);
    D2 = hMMt + vMMt-2*MMt;
    D = sqrt(D2);

%% Perform ISOMAP
    % --- Parameters
    % ke = 10; % Number of nearest neighbors for ISOMAP (Selected k_e = 40)
    ISOoptions.display = 0; % no plot of residual variance and 2-D embedding
    ISOoptions.overlay = 0; % no overlay graph on 2-D embedding
    ISOoptions.verbose = 1; % display progress report

    % --- Perform ISOMAP dimensionality reduction
    [Y, R, Dg] = IsoMap(D, 'k', ke, ISOoptions);

    % --- Store results in structure for further analysis
    ISOMAP.Gamma = transpose(Y.coords{10});     % Low-dimensional embedding coordinates
    ISOMAP.R     = real(R);                           % Residual variance of the embedding
    ISOMAP.Dg    = Dg;                          % Geodesic distance matrix
    norm_gamma_j = sqrt(sum(ISOMAP.Gamma.^2,1));
    norm_gamma_j = repmat(norm_gamma_j,size(DataMatrix,1),1);
    ISOMAP.Phi   = (DataMatrix*ISOMAP.Gamma)./norm_gamma_j; % Pseudomodes
    
    % --- Eigenvalues (Energy levels)
    S = zeros(size(ISOMAP.Gamma,2),1);
    for p=1:size(ISOMAP.Gamma,2)
        S(p) = norm_gamma_j(1,p)^2;
    end
    ISOMAP.S = S;
    