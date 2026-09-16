function plot_FP_PartitionedDomain(X,Y,mat_belongs,cluster_energy_ratio,overlap,CONN)
% This function is employed to plot the clustered fluidic pinball
% Last modidield by Nan DENG at 10:53, 25 May 2018 
% Last modified by Guy Y. CORNEJO MACEDA

%% Load
    NbClusters = size(mat_belongs,2);
    GridElem = CONN.GridElem;
    
%% Plot variables
    % --- Cylinder points
    rondphi=0:pi/100:2*pi+pi/100;
    R=0.5;
    rondx=R*cos(rondphi);
    rondy=R*sin(rondphi);

%% Visualization
belongs = zeros(1,NbClusters);
for i = 1:NbClusters
    cluster_idx = find(mat_belongs(:,i) == 1);
    belongs(cluster_idx) = i;
end 

%% Plot
% --- Quantity to plot
    var_plot = belongs;
    % --- Value range -> depends on the data
    val_min = 1;
    val_max = NbClusters;
    % --- Colormap
    cmp = parula(NbClusters); % Best adapted for colorblindness
    % --- Plot
    hold on
    trisurf (GridElem, X, Y, var_plot, 'facecolor','interp','EdgeColor','none')
    plot3(X(overlap), Y(overlap),10+0*overlap,'o', 'MarkerFaceColor','r','MarkerEdgeColor','r','LineWidth',1)
    shading interp
    % --- Colorbar
    if val_max ~= 1
        clim([val_min val_max]) ;
    end
    colormap(cmp)
    clb = colorbar;
    clb.Label.String = 'Energy ratio';
    clb.Label.Interpreter = 'Latex';
    val_list = sort([cluster_energy_ratio(:)]);
    clb.Ticks=1:NbClusters;
    clb.TickLabels = num2str(val_list(1:end),2);
    % --- Parameters
    set(gca,'DataAspectRatio',[1 1 1]);
    set (gca,'position',[0.05,0.05,0.9,0.9] );
    view(2) ;
    axis tight;
    set (gca,'xtick',[]);
    set (gca,'ytick',[]);
    box on
    % --- Cylinders
    fill3(rondx,0.75+rondy,10+0*rondx,'k')
    fill3(rondx,-0.75+rondy,10+0*rondx,'k')
    fill3(-0.75*sqrt(3)+rondx,0+rondy,10+0*rondx,'k')
    hold off
    % --- Figure parameter
    set(gcf,'unit','normalized','position',[ 0.5020    0.2417    0.3516    0.3333])
    axis tight;
    clb.TickLabelInterpreter='latex';
    clb.Label.FontSize=10;

end 