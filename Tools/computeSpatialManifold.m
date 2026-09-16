function computeSpatialManifold(Data,Grid,CONN,parameters)

%% Parameters
    ke = parameters.SubdomainParameters.SpatialISOMAP.ke;

%% Preprocess data
    DataMatrix = preprocessData(Data,Grid,CONN,parameters.SubdomainParameters.DataType);

%% Compute the temporal manifold
    tmanifold_name = ffp('Data-SpatialManifold',parameters);
    if not(exist(tmanifold_name,'file'))
        tmanifold = computeISOMAPSpatialManifold(DataMatrix,ke);
        save(tmanifold_name,'tmanifold')
        disp('Spatial manifold ready.')
    else
        disp('Spatial manifold already computed.')
    end
