function DataMatrix = preprocessData(Data,Grid,CONN,DataType)

% Guy Y. Cornejo Maceda
% 2024-08-01
% gcornejo@ing.uc3m.es

    % --- data definition
    % *** u(x1,t1)  u(x1,t2)    ...     u(x1,tM)
    % *** u(x2,t1)  u(x2,t2)    ...     u(x2,tM)
    % *** ...       ...         ...     ...
    % *** u(xN,t1)  u(xN,t2)    ...     u(xN,tM)

%% Load data
    U = Data.U;
    V = Data.V;
% --- Remove mean
    UM = mean(U,2); u=U-UM;
    VM = mean(V,2); v=V-VM;

%% Define what to be clustered
    switch DataType
        case 'U'
            DataMatrix=U;
        case 'V'
            DataMatrix=V;
        case 'ufluct'
            DataMatrix=u;
        case 'vfluct'
            DataMatrix=v;
        case 'u2'
            DataMatrix=u.^2;
        case 'v2'
            DataMatrix=v.^2;
        case 'Energy'
            DataMatrix=U.^2+V.^2;
        case 'TKE'
            DataMatrix=u.^2+v.^2;            
        case 'Velocity'
            DataMatrix=[U,V];
        case 'Velocity_fluct'
            DataMatrix=[u,v];
        case 'Vorticity'
            DataMatrix = computeVorticity(U,V,Grid,CONN);
        case 'ReynoldsStress'
            r_uu = u.^2;
            r_vv = v.^2;
            r_uv = u.*v;
            DataMatrix = [r_uu,r_vv,r_uv];
    end
