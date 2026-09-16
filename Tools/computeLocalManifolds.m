function local_manifolds = computeLocalManifolds(parameters)

%% Load
load(ffp('Belongs',parameters),'mat_belongs')
load(ffp('Data',parameters),'U','V','X','Y')

FileName = ffp('LocalManifold_coordinates',parameters);

if exist(FileName,'file')
    load(FileName)
    return
end

%% Extract local manifolds
local_manifolds = extractLocalManifolds(U,V, ...
                                        mat_belongs,...
                                        parameters);

%% Save
save(FileName,'local_manifolds','-v7.3')
