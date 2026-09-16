function parameters=computeOptimalNbSubdomains(parameters)

%% Load the spatial manifold
    tmanifold_name = ffp('Data-SpatialManifold',parameters);
    if not(exist(tmanifold_name,'file'))
        error('Spatial manifold should be computed')
    else
        disp('Loading the temporal manifold.')
        load(tmanifold_name,'tmanifold')
    end

%% Compute explained variance
    NbClusters_list = 1:parameters.SubdomainParameters.MaxNbSubdomains;
    % ---
    [NbCoordinates,parameters] = chooseISOMAPDimensionality(tmanifold,parameters);
    ManifoldCoordinates = tmanifold.Gamma(:,1:NbCoordinates);
    Centroid_1 = mean(ManifoldCoordinates,1);
    TotalIntraClusterVariance_1 = sum((ManifoldCoordinates - Centroid_1).^2,'all');
    % ---
    WCSS = zeros(numel(NbClusters_list),1);
    ExplainedVariance_k = zeros(numel(NbClusters_list),1);
    for p=1:numel(NbClusters_list)
        WCSS_k = zeros(NbClusters_list(p),1);
        parameters.SubdomainParameters.NbSubdomains = NbClusters_list(p);
        Belongs_data = load(ffp('Belongs',parameters));
        for q=1:NbClusters_list(p)
            Centroid = Belongs_data.centroids(q,:);
            ClusterPoints = tmanifold.Gamma(logical(Belongs_data.mat_belongs(:,q)),1:NbCoordinates);
            WCSS_k(q) = sum((ClusterPoints-Centroid).^2,"all");
        end
        WCSS(p) = sum(WCSS_k);
        ExplainedVariance_k(p) = (1-WCSS(p)/TotalIntraClusterVariance_1)*100;
    end

%% Two-line fit criterion
TLF_Error = NaN(numel(NbClusters_list),1);
TLF_MeanR2 = NaN(numel(TLF_Error),1);
for p=1:numel(NbClusters_list)
    % --- Cut data in half
    x1 = NbClusters_list(1:p);
    y1 = ExplainedVariance_k(1:p)';
    x2 = NbClusters_list(p:end);
    y2 = ExplainedVariance_k(p:end)';
    % --- Fit
    [p1,S1] = polyfit(x1,y1,1);
    [p2,S2] = polyfit(x2,y2,1);
    % --- R2
    TLF_MeanR2(p) = (S1.rsquared + S2.rsquared)/2;
    % --- Error
    y1_fit = polyval(p1,x1);
    y2_fit = polyval(p2,x2);
    TLF_Error(p) = sum(abs(y1_fit-y1))+sum(abs(y2_fit-y2)); % Absolute value or not?
end
% --- Criterion
    TLF_Criterion = TLF_MeanR2./TLF_Error;

%% Extract optimal number of clusters
    [~,OptIdx] = max(TLF_Criterion);
    OptimalNbSubdomains = NbClusters_list(OptIdx);

%% Update parameters
    parameters.SubdomainParameters.NbSubdomains = OptimalNbSubdomains;
    % --- Print
    fprintf('The optimal number of clusters following the two-fit line method is: %i. \n',OptimalNbSubdomains)

%% Plot Two-line fit criterion
    figure
    plot(NbClusters_list,TLF_Criterion,'k*-')
    hold on
    plot(NbClusters_list(OptIdx),TLF_Criterion(OptIdx),'ro')
    xlim([0,parameters.SubdomainParameters.MaxNbSubdomains])
    box on
    view(2);
    xlabel('Number of subdomains',"Interpreter","latex","FontSize",10);
    ylabel('R$^2$/$\epsilon$',"Interpreter","latex","FontSize",10);
    xticks(sort([1:10:parameters.SubdomainParameters.MaxNbSubdomains,OptimalNbSubdomains]))
    set(gca,'FontSize',10,'TickLabelInterpreter','latex')
    title('Two line fit method for spatial paritioning')
    figure_name = ffp('Figure-TLF',parameters);
    print(figure_name, '-dpng','-r300')
    pause(0.5)
    close