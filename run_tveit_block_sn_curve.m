% RUN_TVEIT_BLOCK_SN_CURVE
% Clean standalone driver to generate a Fig. 10-style fatigue-life curve
% for one repeatable loading block using the Tveit/Ottosen continuum model.
%
% Main folder: this script only.
% Helper functions: ./src/
%
% User workflow:
%   1) edit the material block below
%   2) choose the model and scale-factor sweep
%   3) choose one loading definition: Section 7, Section 8, or custom
%   4) run the script
%
% Outputs:
%   - loading-block figure
%   - block S-N curve figure
%   - printed summary in MATLAB command window
%   - optional MAT file in ./output/

clear; clc; close all;
addpath(fullfile(fileparts(mfilename('fullpath')), 'src'));

% -------------------------------------------------------------------------
% USER INPUTS: material parameters
% -------------------------------------------------------------------------
material.name = 'SAE 4340 / demo';
material.A    = 0.225;
material.S0   = 490.0;
material.C    = 1.25;
material.K    = 2.65e-5;
material.L    = 14.4;
material.m    = 2.7670;   % used only for the modified model
% material.kappa = 0.5971; % alternative to material.m for modified model

% -------------------------------------------------------------------------
% USER INPUTS: model and block-SN options
% -------------------------------------------------------------------------
options.model = 'modified';          % 'modified' (Tveit) or 'original' (Ottosen)
options.scale_mode = 'alternating'; % 'alternating_only' or 'total'
options.verbose = true;

curve_opts.scale_factors = linspace(0.50, 1.10, 40); % edit as needed
curve_opts.min_blocks    = 8;
curve_opts.max_blocks    = 200;
curve_opts.tol_alpha     = 1e-6;
curve_opts.tol_damage    = 1e-5;
curve_opts.verbose       = true;

% Optional saving of MAT results
options.save_results = true;
options.output_folder = fullfile(fileparts(mfilename('fullpath')), 'output');

% -------------------------------------------------------------------------
% USER INPUTS: choose loading definition
% -------------------------------------------------------------------------
loading_mode = 'section7';   % 'section7', 'section8', or 'custom'

switch lower(loading_mode)
    case 'section7'
        % Irregular uniaxial block inspired by Ottosen Fig. 13
        nsub = 40;  % points per segment
%        base_history = make_history_section7(nsub);
        tp = (0:32).';
        sp = [ ...
              0;   380;  -380;   510;   400;   600;  -200;   250; ...
           -500;     0;  -630;   260;   200;   600;   600;  -350; ...
           -590;   600;   280;   640;   530;   670;   620;   620; ...
           -620;  -280;  -620;  -620;   600;     0;  -690;   560; ...
              0];
    
        t = [];
        sxx = [];
        for i = 1:numel(tp)-1
            ti = linspace(tp(i), tp(i+1), nsub+1).';
            si = linspace(sp(i), sp(i+1), nsub+1).';
            if i > 1
                ti(1) = [];
                si(1) = [];
            end
            t = [t; ti]; %#ok<AGROW>
            sxx = [sxx; si]; %#ok<AGROW>
        end
        history.t   = t;
        history.sxx = sxx;
        history.syy = zeros(size(t));
        history.szz = zeros(size(t));
        history.sxy = zeros(size(t));
        history.syz = zeros(size(t));
        history.szx = zeros(size(t));

        base_history = history;
        loading_label = sprintf('Section 7 irregular block (nsub = %d)', nsub);

    case 'section8'
        % Smooth periodic block inspired by Ottosen Section 8
        sxx_m  = 300;
        sxx_a  = 465;
        sxy_m  = 200;
        sxy_a  = 269;
        phi_deg = 0;
        npts   = 1001;
        base_history = make_history_section8(sxx_m, sxx_a, sxy_m, sxy_a, phi_deg, npts);
        loading_label = sprintf('Section 8 block (phi = %.1f deg)', phi_deg);

    case 'custom'
        % Define your own repeatable loading block here.
        % The first and last stress states should match.
        t = linspace(0, 1, 1001).';
        base_history.t   = t;
        base_history.sxx = 300 + 465*sin(2*pi*t);
        base_history.syy = zeros(size(t));
        base_history.szz = zeros(size(t));
        base_history.sxy = 200 - 269*cos(2*pi*t);
        base_history.syz = zeros(size(t));
        base_history.szx = zeros(size(t));
        loading_label = 'Custom repeatable loading block';

    otherwise
        error('Unknown loading_mode: %s', loading_mode);
end

% -------------------------------------------------------------------------
% Plot loading block
% -------------------------------------------------------------------------
plot_loading_block(base_history, loading_label);

% -------------------------------------------------------------------------
% Run block-SN sweep
% -------------------------------------------------------------------------
results = tveit_block_sn_curve(material, base_history, options, curve_opts);

% -------------------------------------------------------------------------
% Plot Woehler-like curve
% -------------------------------------------------------------------------
figure('Color','w','Name','Tveit/Ottosen block S-N curve');
semilogx(results.Nf, results.sigma_eqv, '-o', 'LineWidth', 1.5, 'MarkerSize', 6);
grid on; box on;
xlabel('Predicted fatigue life, N_f [blocks]');
ylabel('\sigma_{eqv} [MPa]');
title(sprintf('Block S-N curve (%s model, scaling = %s)', options.model, options.scale_mode));

% -------------------------------------------------------------------------
% Print summary table
% -------------------------------------------------------------------------
fprintf('\n====================================================================\n');
fprintf('Block S-N sweep summary\n');
fprintf('====================================================================\n');
fprintf('Material : %s\n', material.name);
fprintf('Model    : %s\n', options.model);
fprintf('Scaling  : %s\n', options.scale_mode);
fprintf('Loading  : %s\n', loading_label);
fprintf('--------------------------------------------------------------------\n');
fprintf('%8s %14s %14s %22s\n', 'scale', 'sigma_eqv', 'Nf [blocks]', 'termination');
for i = 1:numel(results.scale_factor)
    fprintf('%8.3f %14.6f %14.6e %22s\n', ...
        results.scale_factor(i), results.sigma_eqv(i), results.Nf(i), results.termination{i});
end
fprintf('====================================================================\n\n');

% -------------------------------------------------------------------------
% Optional save
% -------------------------------------------------------------------------
if isfield(options, 'save_results') && options.save_results
    if ~exist(options.output_folder, 'dir')
        mkdir(options.output_folder);
    end
    save(fullfile(options.output_folder, 'tveit_block_sn_results.mat'), ...
        'results', 'material', 'options', 'curve_opts', 'base_history', 'loading_mode');
end
