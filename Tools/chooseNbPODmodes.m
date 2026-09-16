function [NbModes,parameters] = chooseNbPODmodes(local_manifolds,parameters)

if isfloat(parameters.SubsequenceParameters.POD.NbModes)
    NbModes = parameters.SubsequenceParameters.POD.NbModes;
else
    % --- Energy ratio
    figure
    hold on
    for p=1:size(local_manifolds,1)
        mode_energies=local_manifolds{p}.S;
        mode_energy_fraction=mode_energies/sum(mode_energies);
        plot(mode_energy_fraction,'o-')
    end
    legend
    title('Mode energy fraction')
    xlabel('Mode','Interpreter','latex')
    ylabel('Energy fraction','Interpreter','latex')
    figure_name = ffp('Figure-POD_EnergyRatio',parameters);
    print(figure_name, '-dpng','-r300')
    NbModes = input('Give the number of POD modes for the clustering:\n');
end
parameters.SubsequenceParameters.POD.NbModes = NbModes;
