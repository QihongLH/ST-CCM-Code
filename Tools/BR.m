function out=BR(Levels)
if nargin<1
    Levels = 64;
end

B = [0.75,0.75,1];
R = [1,0.325,0.25];


out = veclinspace(B,R,Levels);
end

function vls=veclinspace(g,w,l)
    vls = [linspace(g(1),w(1),l)',...
           linspace(g(2),w(2),l)',...
           linspace(g(3),w(3),l)'];
end