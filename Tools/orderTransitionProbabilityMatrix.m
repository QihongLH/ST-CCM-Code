function NewIndices=orderTransitionProbabilityMatrix(MatIn)
% This function gives the indices to reorganize the transition probability
% matrix.

n = size(MatIn,1);
Indices = 1:n;
NewIndices = [];
[x,~]=find(MatIn==max(MatIn,[],"all"));
NewIndices = [NewIndices,Indices(x)];
Indices(x)=[];
for p=1:(size(MatIn,1)-1)
    [~,y] = max(MatIn(NewIndices(end),Indices));
    NewIndices = [NewIndices,Indices(y)];
    Indices(y)=[];
end