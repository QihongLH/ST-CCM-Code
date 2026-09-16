function CycleDetectOrder=ComputeCycleDetectOrder(TrMat)
% This function detects cycles in a transition matrix and gives the indices
% for a reorganization of the matrix.
% It also gives the cycles.

%% Initizalition
    NElem = size(TrMat,1);
    IdxList = 1:NElem;
    CycleDetectOrder = zeros(1,NElem);
    DiagElem = zeros(NElem,1);
    TrMatRem = TrMat;
%% Loop for extracting cycles
    % Start with biggest element in the diagonal
    for p=1:NElem
        DiagElem(p) = TrMat(p,p);
        TrMatRem(p,p) = 0;
    end
    [~,MaxDiag]=max(DiagElem);
    % Add element
    CycleDetectOrder(1) = MaxDiag;
    % Update data
    IdxList(MaxDiag) = [];
    TrMatRem(:,MaxDiag) = [];

    % Detect a loop
    for p=1:(NElem-1)
        CurrentElem = CycleDetectOrder(p);
        [~,NextElem] = max(TrMatRem(CurrentElem,:));
        % Add element
        CycleDetectOrder(p+1) = IdxList(NextElem);
        % Update data
        IdxList(NextElem) = [];
        TrMatRem(:,NextElem) = [];
    end