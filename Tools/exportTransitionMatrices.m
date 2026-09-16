function exportTransitionMatrices(Name,NumberClusters,parameters)

%% Load
    load(sprintf("Output/%s/TrPrMat_%s_C%i.mat",parameters.DataName,Name,NumberClusters),"TrPrMat")
    load(sprintf("Output/%s/TrTiMat_%s_C%i.mat",parameters.DataName,Name,NumberClusters),"TrTiMat")
    TrPrMat = transpose(TrPrMat);
    TrTiMat = transpose(TrTiMat);

%% Plot transition probability matrix
figure
% --- Set colormap
    colormap((WRBla(64)))
    clm = WRBla(64);
    clmval = linspace(0,1,64);
    n = size(TrPrMat, 1);
% --- Grid coordinates
    [x, y] = meshgrid(1:n, 1:n);
    y = (n - y + 1);   % flip y-axis so row 1 is at top
% --- Scatter plot: 4th argument = color data
    hold on
    for idxp = 1:numel(x(:))
        r=0.5*sqrt(TrPrMat(idxp))*0.95;
        d = r*2;
        px = x(idxp)-r;
        py = y(idxp)-r;
        col = interp1(clmval,clm,TrPrMat(idxp));
        h = rectangle('Position',[px py d d],'Curvature',[1,1],'FaceColor',col);
    end
% --- Draw cluster/grid lines in gray
for p = 1:(NumberClusters-1)
    % --- Vertical lines
    plot([p p]+0.5, [0.5 NumberClusters+0.5], 'Color', [0.6 0.6 0.6], 'LineWidth', 1)
    % --- Horizontal lines
    plot([0.5 NumberClusters+0.5], [p p]+0.5, 'Color', [0.6 0.6 0.6], 'LineWidth', 1)
end
hold off
% --- Axis and ticks
    axis equal
    axis tight
    grid off
    box on

ClusterNames = arrayfun(@num2str, 1:NumberClusters, 'UniformOutput', false);

xticks(1:NumberClusters)
xticklabels(ClusterNames)
yticks(1:NumberClusters)
yticklabels(flip(ClusterNames))
set(gca, "XAxisLocation", "top")
set(gca, "TickDir", "none")
% ---- Figure size
    set(gcf,"Position",[0,0,400,350])
    set(gca,"DataAspectRatio",[1,1,1])
    set(gca,'FontSize',10)
% --- Colorbar
    hb = colorbar;
    caxis([0,1])
    hb.TickLabelInterpreter = "latex";
    set(gca,"TickLabelInterpreter","latex")
    hb.Position(3) = 0.02;
    hb.FontSize = 10;


set(gcf,'Units','centimeters')
set(gcf,'Position',[0,0,7,5])
set(gca,'Position',[ 0.0500    0.1100    0.7750    0.7906])

% --- Save
print(sprintf("Output/%s/Figures/TrPrMat_%s_C%i.png",parameters.DataName,Name,NumberClusters),"-dpng","-r300","-vector")
print(sprintf("Output/%s/Figures/TrPrMat_%s_C%i.eps",parameters.DataName,Name,NumberClusters),"-depsc","-r300","-vector","-tiff")
pause(0.5)
close

%% Time Transition Matrix

figure;
% --- Set colormap
    colormap((WBluBla(64)))
    clm=colormap((WBluBla(64)));
    minTrTiMat = min(TrTiMat(:));
    maxTrTiMat = max(TrTiMat(:));
    clmval = linspace(minTrTiMat,maxTrTiMat,64);
    n = size(TrTiMat, 1);
% --- Grid coordinates
    [x, y] = meshgrid(1:n, 1:n);
    y = (n - y + 1);   % flip y-axis so row 1 is at top
hold on
for idxp = 1:numel(x(:))
    val = sqrt((TrTiMat(idxp)-minTrTiMat)/(maxTrTiMat-minTrTiMat));
    r=0.5*val*0.95;
    d = r*2;
    px = x(idxp)-r;
    py = y(idxp)-r;
    col = interp1(clmval,clm,TrTiMat(idxp));
    h = rectangle('Position',[px py d d],'Curvature',[1,1],'FaceColor',col);
end

% --- Draw cluster/grid lines in gray
for p = 1:(NumberClusters-1)
    % --- Vertical lines
    plot([p p]+0.5, [0.5 NumberClusters+0.5], 'Color', [0.6 0.6 0.6], 'LineWidth', 1)
    % --- Horizontal lines
    plot([0.5 NumberClusters+0.5], [p p]+0.5, 'Color', [0.6 0.6 0.6], 'LineWidth', 1)
end
hold off

% --- Axis and ticks
axis equal
axis tight
grid off
box on

ClusterNames = arrayfun(@num2str, 1:NumberClusters, 'UniformOutput', false);

xticks(1:NumberClusters)
xticklabels(ClusterNames)
yticks(1:NumberClusters)
yticklabels(flip(ClusterNames))
set(gca, "XAxisLocation", "top")
set(gca, "TickDir", "none")

% --- Figure size
set(gcf,"Position",[0,0,400,350])
set(gca,"DataAspectRatio",[1,1,1])
set(gca,'FontSize',10)

% --- Colorbar
hb = colorbar;
caxis([minTrTiMat,maxTrTiMat])
hb.TickLabelInterpreter = "latex";
set(gca,"TickLabelInterpreter","latex")
hb.Position(3) = 0.02;
hb.Label.String = "c. t. u.";
hb.Label.Interpreter = 'Latex';
hb.FontSize = 10;

set(gcf,'Units','centimeters')
set(gcf,'Position',[0,0,7,5])
set(gca,'Position',[ 0.0500    0.1100    0.7750    0.7906])

% --- Save
    pause(0.5)
    print(sprintf("Output/%s/Figures/TrTiMat_%s_C%i.png",parameters.DataName,Name,NumberClusters),"-dpng","-r300","-vector")
    print(sprintf("Output/%s/Figures/TrTiMat_%s_C%i.eps",parameters.DataName,Name,NumberClusters),"-depsc","-r300","-vector","-tiff")
    pause(0.5)
    close
