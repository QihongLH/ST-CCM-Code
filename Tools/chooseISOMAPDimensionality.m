function [tman_dim,parameters] = chooseISOMAPDimensionality(tmanifold,parameters)
    
    if isfloat(parameters.SubdomainParameters.SpatialISOMAP.NbCoordinates)
        tman_dim = parameters.SubdomainParameters.SpatialISOMAP.NbCoordinates;
    else
        % --- Residual variance
    figure
    plot(1:size(tmanifold.R,2),tmanifold.R,'ko-')
    box on
    xlabel('Dimensionality')
    ylabel('Residual variance')
    title(sprintf('%s - ke=%i',strrep(parameters.DataName,'_',' '),parameters.SubdomainParameters.SpatialISOMAP.ke))
    figure_name = ffp('Figure-SM_ResidualVariance',parameters);
    print(figure_name, '-dpng','-r300')
        tman_dim = input('Give the number of manifold coordinates to be chosen based on the residual variance:\n');
    end
    parameters.SubdomainParameters.SpatialISOMAP.NbCoordinates = tman_dim;
