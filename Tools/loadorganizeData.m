function [Data,Grid,CONN,parameters,X,Y] = loadorganizeData(parameters)

% --- Check the dimension of the data
if isfield(parameters,'Dimension') % ** Update the parameter files
    Is3D = parameters.Dimension==3;
else
    Is3D = false;
    parameters.Dimension=2;
end

%% Load
if Is3D
    load(ffp('Data',parameters),'U','V','W','X','Y','Z')
    % --- Save grid data
    Grid.X = X; Grid.Y = Y; Grid.Z = Z;
    Data.U = U;
    Data.V = V;
    Data.W = W;
else % 2D
    load(ffp('Data',parameters),'U','V','X','Y')
    % --- Save grid data
    Grid.X = X; Grid.Y = Y;
    Data.U = U;
    Data.V = V;
end

%% Prepare data
CONN = [];
if strcmp(parameters.Grid,'Nonuniform')
        % --- Load connectivity matrix
        load(ffp('Data',parameters),'Weight','GridElem');
        CONN.GridElem = GridElem;
        CONN.Weight = Weight;
end
