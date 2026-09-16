function out=WBluBla(Levels)
if nargin<1
    Levels = 64;
end

W = [1,1,1];
Bu = [0,0,1];
Ba = 0*[88,9,79]/255;
% Ba = 0.5*[0,0,1];

LevelsOnSide = ceil(Levels/2+0.25);

% -- 5-5
GW = veclinspace(W,Bu,LevelsOnSide);
WP = veclinspace(Bu,Ba,LevelsOnSide);

%-- 7-3
LevelsOnSide1=floor(0.7*Levels);
LevelsOnSide2=ceil(0.3*Levels);
GW = veclinspace(W,Bu,LevelsOnSide1);
WP = veclinspace(Bu,Ba,LevelsOnSide2);

out = [GW;WP];
% if mod(Levels,2)==0
%     out = [GW(1:end-1,:);WP(2:end,:)];
% else
%     out = [GW(1:end,:);WP(2:end,:)];
% end

end

function vls=veclinspace(g,w,l)
    vls = [linspace(g(1),w(1),l)',...
           linspace(g(2),w(2),l)',...
           linspace(g(3),w(3),l)'];
end