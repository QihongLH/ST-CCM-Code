function exportMapNetwork(Data,Name,NumberClusters,parameters)
%% Load
    load(sprintf("Output/%s/TrPrMat_%s_C%i.mat",parameters.DataName,Name,NumberClusters))

%% PreProcess command
% load
    load(sprintf("Output/%s/ClusterBelongs_%s_C%i.mat",parameters.DataName,Name,NumberClusters));
    NbFeatures = size(Data,2);
  
%% Preprocess data points
% --- Load
    load(sprintf("Output/%s/ClusterBelongs_%s_C%i.mat",parameters.DataName,Name,NumberClusters));
    load(sprintf("Output/%s/Coordinates_%s_C%i.mat",parameters.DataName,Name,NumberClusters));
% --- Preprocess
    PM_centroids  = Gamma(1:NumberClusters,:);
    PN_points = Gamma((NumberClusters+1):end,:);

%% Find the connections
    [r,c]=find(TrPrMat>0);
    OutInVal = [r,c,TrPrMat(TrPrMat(:)>0)];

%% Plot clusters and centroids on the proximity map
EdgeCMP = BR(10);
LWlist = linspace(0.5,5,10);
figure
hold on
for val=1:10
    OutInVal_ = OutInVal(OutInVal(:,3)>((val-1)/10),:);
    OutInVal_ = OutInVal_(OutInVal_(:,3)<=((val)/10),:);
    G = digraph(OutInVal_(:,1),OutInVal_(:,2));
    h = plot(G);
    h.XData = PM_centroids(1:max([OutInVal_(:,1);OutInVal_(:,2)]),1);
    h.YData = PM_centroids(1:max([OutInVal_(:,1);OutInVal_(:,2)]),2);
    h.NodeLabel = {};
    h.MarkerSize = 10;
    h.EdgeColor = EdgeCMP(val,:);
    h.LineWidth = LWlist(val);
    h.ArrowSize = 5*LWlist(val);
    h.EdgeAlpha = 1;
    h.ArrowPosition = 0.85;
end

%% Plot centroids
cmpt=1;
for p=1:NumberClusters
    scatter(PM_centroids(p,1),PM_centroids(p,2),500,"o","MarkerFaceColor",...
        "w","MarkerEdgeColor",[0,0,0],"LineWidth",.5)
    cmpt=cmpt+1;
end
%% Options
 box on
 xmin = min(PN_points(:,1)); xmax = max(PN_points(:,1)); dx = 0.05*(xmax-xmin);
 ymin = min(PN_points(:,2)); ymax = max(PN_points(:,2)); dy = 0.05*(ymax-ymin);
 axis([xmin-dx,xmax+dx,ymin-dy,ymax+dy])

%%
ColorScale = linspace(0,1,256)';
cmp = repmat(flip(ColorScale),1,3);

%%
set(gcf,"Position",[0,0,300,300])
ax=axis;
set(gca,"DataAspectRatio",[1/(ax(4)-ax(3)),1/(ax(2)-ax(1)),1])
set(gca,"TickLabelInterpreter","latex")

%%
xlabel('')
ylabel('')
xticks('')
yticks('')

pause(0.5)
% --- Save
print(sprintf("Output/%s/Figures/PM_%s_C%i_Network.eps",parameters.DataName,Name,NumberClusters),"-depsc","-r600","-vector","-tiff")
pause(0.5)
close