function four_port_mpc_fig37_simulator()
% FOUR_PORT_MPC_FIG37_SIMULATOR
% Complete single-file MATLAB GUI & switching solver for Figure 37:
% "Partially Isolated integrated four-port converter" (Ref. [27]: Qian et al., 2010)
% from Chanu & Subramanian, IEEE Access, Vol. 13, 2025 (pp. 152161-152197).
%
% Save as: four_port_mpc_fig37_simulator.m and click Run (F5).

    close all force;

    % Main Window
    hFig = figure( ...
        'Name', 'Fig. 37: Partially Isolated Integrated Four-Port MPC Simulator & PDF Analysis', ...
        'NumberTitle', 'off', ...
        'Color', [0.95 0.96 0.98], ...
        'Units', 'normalized', ...
        'Position', [0.02 0.04 0.96 0.89], ...
        'MenuBar', 'figure', ...
        'ToolBar', 'figure');

    S = struct();
    S.hFig = hFig;
    S.hasResults = false;

    % -------------------- LEFT COLUMN: SCHEMATIC + CONTROLS --------------------
    S.schemaPanel = uipanel( ...
        'Parent', hFig, ...
        'Title', ' Figure 37: Partially Isolated Integrated Four-Port Converter (Ref. [27]) ', ...
        'FontWeight', 'bold', 'FontSize', 10, ...
        'BackgroundColor', [1 1 1], ...
        'ForegroundColor', [0.08 0.25 0.48], ...
        'Units', 'normalized', ...
        'Position', [0.01 0.49 0.34 0.49]);

    S.axCircuit = axes( ...
        'Parent', S.schemaPanel, ...
        'Units', 'normalized', ...
        'Position', [0.02 0.02 0.96 0.95]);

    S.ctrlPanel = uipanel( ...
        'Parent', hFig, ...
        'Title', ' Input Parameters & Simulation Control ', ...
        'FontWeight', 'bold', 'FontSize', 10, ...
        'BackgroundColor', [0.97 0.98 0.99], ...
        'ForegroundColor', [0.08 0.25 0.48], ...
        'Units', 'normalized', ...
        'Position', [0.01 0.02 0.34 0.46]);

    % Preset selector
    uicontrol('Parent', S.ctrlPanel, 'Style', 'text', ...
        'String', 'Benchmark Preset:', 'FontWeight', 'bold', 'FontSize', 8.5, ...
        'BackgroundColor', [0.97 0.98 0.99], 'HorizontalAlignment', 'left', ...
        'Units', 'normalized', 'Position', [0.02 0.89 0.28 0.08]);

    presetList = { ...
        'Fig. 37 / Ref [27] Nominal (Vo=12V, 40W, 100kHz)', ...
        'Fig. 37 / Ref [27] Battery Discharge (Vo=12V, 60W)', ...
        'Table 20 [176] FB TPC Benchmark (Vo=100V, 600W)', ...
        'Table 20 [59] DAB+FB Benchmark (Vo=12V, 1kW)', ...
        'Table 20 [36] Bidir PWM+SRC (Vo=14V, 150W)'};

    S.presetPopup = uicontrol('Parent', S.ctrlPanel, 'Style', 'popupmenu', ...
        'String', presetList, 'Value', 1, 'FontSize', 8.5, ...
        'BackgroundColor', [1 1 1], ...
        'Units', 'normalized', 'Position', [0.30 0.89 0.68 0.09], ...
        'Callback', @onPresetChange);

    % Parameter fields (4 rows x 4 columns)
    labels = { ...
        'Vs (V)',    'Vw (V)',    'Vb (V)',    'Vo_ref (V)'; ...
        'Ipv (A)',   'Iw (A)',    'RL (Ohm)',  'Turns (n)'; ...
        'D1',        'D2',        'D3',        'fs (kHz)'; ...
        'Lm (uH)',   'Lo (uH)',   'Co (uF)',   'Rb (Ohm)'};

    tags = { ...
        'Vs',   'Vw',   'Vb',   'Vo_ref'; ...
        'Ipv',  'Iw',   'RL',   'n'; ...
        'D1',   'D2',   'D3',   'fs_kHz'; ...
        'Lm_uH','Lo_uH','Co_uF','Rb'};

    S.edits = struct();
    for r = 1:4
        yRow = 0.77 - (r-1)*0.125;
        for c = 1:4
            xCol = 0.02 + (c-1)*0.245;
            uicontrol('Parent', S.ctrlPanel, 'Style', 'text', ...
                'String', labels{r,c}, 'FontSize', 8, 'FontWeight', 'bold', ...
                'BackgroundColor', [0.97 0.98 0.99], 'HorizontalAlignment', 'left', ...
                'Units', 'normalized', 'Position', [xCol yRow+0.055 0.22 0.05]);
            S.edits.(tags{r,c}) = uicontrol('Parent', S.ctrlPanel, 'Style', 'edit', ...
                'String', '0', 'FontSize', 8.5, 'BackgroundColor', [1 1 1], ...
                'Units', 'normalized', 'Position', [xCol yRow 0.22 0.058]);
        end
    end

    % Options checkboxes
    S.chkClosedLoop = uicontrol('Parent', S.ctrlPanel, 'Style', 'checkbox', ...
        'String', 'Closed-Loop PI Control (OVR + SVR + WVR)', 'Value', 1, ...
        'FontSize', 8.2, 'FontWeight', 'bold', 'BackgroundColor', [0.97 0.98 0.99], ...
        'Units', 'normalized', 'Position', [0.02 0.28 0.56 0.065]);

    S.chkAutoBal = uicontrol('Parent', S.ctrlPanel, 'Style', 'checkbox', ...
        'String', 'Auto Volt-Sec Bal (D1)', 'Value', 1, ...
        'FontSize', 8.2, 'FontWeight', 'bold', 'BackgroundColor', [0.97 0.98 0.99], ...
        'Units', 'normalized', 'Position', [0.59 0.28 0.39 0.065]);

    % Action Buttons
    S.btnSimulate = uicontrol('Parent', S.ctrlPanel, 'Style', 'pushbutton', ...
        'String', 'SIMULATE', 'FontSize', 11, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.09 0.56 0.27], 'ForegroundColor', [1 1 1], ...
        'Units', 'normalized', 'Position', [0.02 0.13 0.34 0.13], ...
        'Callback', @onSimulateClick);

    S.btnReset = uicontrol('Parent', S.ctrlPanel, 'Style', 'pushbutton', ...
        'String', 'Reset', 'FontSize', 9, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.88 0.90 0.93], ...
        'Units', 'normalized', 'Position', [0.38 0.13 0.16 0.13], ...
        'Callback', @onResetClick);

    S.btnPopOut = uicontrol('Parent', S.ctrlPanel, 'Style', 'pushbutton', ...
        'String', 'Pop-Out Figures', 'FontSize', 8.5, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.16 0.42 0.68], 'ForegroundColor', [1 1 1], ...
        'Enable', 'off', ...
        'Units', 'normalized', 'Position', [0.56 0.13 0.21 0.13], ...
        'Callback', @onPopOutClick);

    S.btnSimulink = uicontrol('Parent', S.ctrlPanel, 'Style', 'pushbutton', ...
        'String', 'Build Simulink', 'FontSize', 8.5, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.42 0.32 0.62], 'ForegroundColor', [1 1 1], ...
        'Units', 'normalized', 'Position', [0.79 0.13 0.19 0.13], ...
        'Callback', @onBuildSimulinkClick);

    % Status bar
    S.statusText = uicontrol('Parent', S.ctrlPanel, 'Style', 'text', ...
        'String', 'Status: Ready. Adjust inputs if desired and click SIMULATE.', ...
        'FontSize', 8.2, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.91 0.94 0.98], 'ForegroundColor', [0.08 0.22 0.42], ...
        'HorizontalAlignment', 'left', ...
        'Units', 'normalized', 'Position', [0.02 0.02 0.96 0.085]);

    % -------------------- RIGHT COLUMN: RESULTS / GRAPHS --------------------
    S.rightPanel = uipanel( ...
        'Parent', hFig, ...
        'Title', ' Simulation Outputs, Waveforms & PDF Comparisons ', ...
        'FontWeight', 'bold', 'FontSize', 10, ...
        'BackgroundColor', [0.98 0.98 0.99], ...
        'ForegroundColor', [0.08 0.25 0.48], ...
        'Units', 'normalized', ...
        'Position', [0.36 0.02 0.63 0.96]);

    % Wait placeholder (visible BEFORE clicking SIMULATE)
    S.waitPanel = uipanel( ...
        'Parent', S.rightPanel, ...
        'BorderType', 'none', ...
        'BackgroundColor', [0.98 0.99 1.00], ...
        'Units', 'normalized', ...
        'Position', [0.02 0.02 0.96 0.96], ...
        'Visible', 'on');

    waitMsg = { ...
        'FIGURE 37 SIMULATION DASHBOARD READY', ...
        '', ...
        'All graphs, waveforms, and PDF comparisons are currently hidden.', ...
        'Click the green [ SIMULATE ] button on the left panel to:', ...
        '', ...
        '  1. Solve the Figure 37 Partially Isolated Four-Port Converter dynamics', ...
        '  2. Verify input/output voltages, currents, powers & efficiency against Ref. [27]', ...
        '  3. Plot steady-state, switching (100 kHz), ZVS & dynamic step-response waveforms', ...
        '  4. Generate all PDF comparisons (Tables 3, 4-8, 10, 12-16, 18, 20 & Figs. 1, 22, 34)'};

    uicontrol('Parent', S.waitPanel, 'Style', 'text', ...
        'String', waitMsg, 'FontSize', 11.5, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.98 0.99 1.00], 'ForegroundColor', [0.15 0.28 0.45], ...
        'HorizontalAlignment', 'left', ...
        'Units', 'normalized', 'Position', [0.10 0.28 0.82 0.48]);

    % Tab Group (HIDDEN until SIMULATE is clicked)
    S.tabGroup = uitabgroup('Parent', S.rightPanel, ...
        'Units', 'normalized', 'Position', [0.01 0.01 0.98 0.98], ...
        'Visible', 'off');

    S.tabs(1) = uitab('Parent', S.tabGroup, 'Title', '1. Results & Port Waveforms', 'BackgroundColor', [1 1 1]);
    S.tabs(2) = uitab('Parent', S.tabGroup, 'Title', '2. Switching & ZVS (Ts Zoom)', 'BackgroundColor', [1 1 1]);
    S.tabs(3) = uitab('Parent', S.tabGroup, 'Title', '3. Dynamic Step & Sweeps', 'BackgroundColor', [1 1 1]);
    S.tabs(4) = uitab('Parent', S.tabGroup, 'Title', '4. PDF Table 20 (Part. Isolated)', 'BackgroundColor', [1 1 1]);
    S.tabs(5) = uitab('Parent', S.tabGroup, 'Title', '5. PDF Figs 22 & 34 (Losses)', 'BackgroundColor', [1 1 1]);
    S.tabs(6) = uitab('Parent', S.tabGroup, 'Title', '6. PDF Fig 1 & All MPCs', 'BackgroundColor', [1 1 1]);

    % Load default preset and draw clean schematic
    guidata(hFig, S);
    loadPreset(hFig, 1);
end

% =========================================================================
% PRESET & UI HELPERS
% =========================================================================
function p = getPresetParams(idx)
    switch idx
        case 1 % Fig. 37 / Ref [27] Nominal Prototype (12V, 40W, 100kHz)
            p = struct('name','Fig. 37 / Ref [27] Nominal (40W, 12V)', ...
                'Vs',35.0, 'Vw',28.0, 'Vb',14.0, 'Vo_ref',12.0, ...
                'Ipv',1.20, 'Iw',1.00, 'RL',3.60, 'n',1.0, ...
                'D1',0.4286, 'D2',0.1800, 'D3',0.1586, 'fs_kHz',100.0, ...
                'Lm_uH',200.0, 'Lo_uH',47.0, 'Co_uF',470.0, 'Rb',0.05, ...
                'Ron',0.02, 'rL',0.03, 'Cb_uF',470.0, 'Cs_uF',220.0, 'Cw_uF',220.0);
        case 2 % Fig. 37 / Ref [27] High Load / Battery Discharging
            p = struct('name','Fig. 37 / Ref [27] Battery Discharge (60W, 12V)', ...
                'Vs',32.0, 'Vw',22.0, 'Vb',14.0, 'Vo_ref',12.0, ...
                'Ipv',0.60, 'Iw',0.50, 'RL',2.40, 'n',1.0, ...
                'D1',0.4286, 'D2',0.2200, 'D3',0.2000, 'fs_kHz',100.0, ...
                'Lm_uH',200.0, 'Lo_uH',47.0, 'Co_uF',470.0, 'Rb',0.05, ...
                'Ron',0.02, 'rL',0.03, 'Cb_uF',470.0, 'Cs_uF',220.0, 'Cw_uF',220.0);
        case 3 % PDF Table 20 [176] FB TPC Benchmark (600W, 100V, 100kHz)
            p = struct('name','Table 20 [176] FB TPC (600W, 100V)', ...
                'Vs',45.0, 'Vw',35.0, 'Vb',30.0, 'Vo_ref',100.0, ...
                'Ipv',8.50, 'Iw',6.50, 'RL',16.67, 'n',4.0, ...
                'D1',0.4167, 'D2',0.2800, 'D3',0.1800, 'fs_kHz',100.0, ...
                'Lm_uH',150.0, 'Lo_uH',120.0, 'Co_uF',220.0, 'Rb',0.06, ...
                'Ron',0.012, 'rL',0.02, 'Cb_uF',470.0, 'Cs_uF',220.0, 'Cw_uF',220.0);
        case 4 % PDF Table 20 [59] DAB+FB Benchmark (1kW, 12V, 50kHz)
            p = struct('name','Table 20 [59] DAB+FB (1kW, 12V)', ...
                'Vs',52.0, 'Vw',48.0, 'Vb',40.0, 'Vo_ref',12.0, ...
                'Ipv',12.0, 'Iw',10.0, 'RL',0.144, 'n',0.65, ...
                'D1',0.2310, 'D2',0.4200, 'D3',0.3000, 'fs_kHz',50.0, ...
                'Lm_uH',40.0, 'Lo_uH',8.0, 'Co_uF',4700.0, 'Rb',0.02, ...
                'Ron',0.003, 'rL',0.005, 'Cb_uF',2200.0, 'Cs_uF',1000.0, 'Cw_uF',1000.0);
        otherwise % PDF Table 20 [36] Bidir PWM+SRC (150W, 14V, 176kHz)
            p = struct('name','Table 20 [36] Bidir PWM+SRC (150W, 14V)', ...
                'Vs',36.0, 'Vw',36.0, 'Vb',18.0, 'Vo_ref',14.0, ...
                'Ipv',2.80, 'Iw',2.00, 'RL',1.307, 'n',1.0, ...
                'D1',0.3889, 'D2',0.2000, 'D3',0.1889, 'fs_kHz',176.0, ...
                'Lm_uH',100.0, 'Lo_uH',22.0, 'Co_uF',470.0, 'Rb',0.04, ...
                'Ron',0.015, 'rL',0.02, 'Cb_uF',470.0, 'Cs_uF',220.0, 'Cw_uF',220.0);
    end
end

function loadPreset(hFig, idx)
    S = guidata(hFig);
    p = getPresetParams(idx);
    S.currentPreset = p;
    writeParamsToUI(S, p);
    drawFig37Schematic(S.axCircuit, p, []);
    guidata(hFig, S);
end

function writeParamsToUI(S, p)
    fields = {'Vs','Vw','Vb','Vo_ref','Ipv','Iw','RL','n','D1','D2','D3','fs_kHz','Lm_uH','Lo_uH','Co_uF','Rb'};
    for k = 1:numel(fields)
        f = fields{k};
        set(S.edits.(f), 'String', num2str(p.(f), '%.4g'));
    end
end

function p = readParamsFromUI(S)
    p = S.currentPreset;
    fields = {'Vs','Vw','Vb','Vo_ref','Ipv','Iw','RL','n','D1','D2','D3','fs_kHz','Lm_uH','Lo_uH','Co_uF','Rb'};
    for k = 1:numel(fields)
        f = fields{k};
        val = str2double(get(S.edits.(f), 'String'));
        if isnan(val) || ~isfinite(val)
            error('Invalid numeric input for %s.', f);
        end
        p.(f) = val;
    end
    p.closedLoop = logical(get(S.chkClosedLoop, 'Value'));
    p.autoBal    = logical(get(S.chkAutoBal, 'Value'));

    % Safety clamps
    p.Vs     = max(5, p.Vs);
    p.Vw     = max(5, p.Vw);
    p.Vb     = max(5, p.Vb);
    p.Vo_ref = max(1, p.Vo_ref);
    p.RL     = max(0.05, p.RL);
    p.n      = max(0.05, p.n);
    p.fs_kHz = max(5, p.fs_kHz);
    p.Lm_uH  = max(5, p.Lm_uH);
    p.Lo_uH  = max(1, p.Lo_uH);
    p.Co_uF  = max(10, p.Co_uF);
    p.Rb     = max(0.005, p.Rb);
    p.D2     = min(0.45, max(0.02, p.D2));
    p.D3     = min(0.45, max(0.02, p.D3));

    if p.autoBal
        p.D1 = ((p.Vs - p.Vb)*p.D2 + (p.Vw - p.Vb)*p.D3) / p.Vb;
        p.D1 = min(0.75, max(0.05, p.D1));
        set(S.edits.D1, 'String', num2str(p.D1, '%.4g'));
    end
    tot = p.D1 + p.D2 + p.D3;
    if tot > 0.96
        sc = 0.96 / tot;
        p.D1 = p.D1 * sc; p.D2 = p.D2 * sc; p.D3 = p.D3 * sc;
        set(S.edits.D1, 'String', num2str(p.D1, '%.4g'));
        set(S.edits.D2, 'String', num2str(p.D2, '%.4g'));
        set(S.edits.D3, 'String', num2str(p.D3, '%.4g'));
    end
end

% =========================================================================
% CALLBACKS
% =========================================================================
function onPresetChange(hObj, ~)
    hFig = ancestor(hObj, 'figure');
    idx = get(hObj, 'Value');
    loadPreset(hFig, idx);
    S = guidata(hFig);
    set(S.statusText, 'String', 'Preset loaded. Click SIMULATE to run and update graphs.');
end

function onResetClick(hObj, ~)
    hFig = ancestor(hObj, 'figure');
    S = guidata(hFig);
    set(S.presetPopup, 'Value', 1);
    set(S.chkClosedLoop, 'Value', 1);
    set(S.chkAutoBal, 'Value', 1);
    loadPreset(hFig, 1);
    S = guidata(hFig);
    set(S.tabGroup, 'Visible', 'off');
    set(S.waitPanel, 'Visible', 'on');
    set(S.btnPopOut, 'Enable', 'off');
    S.hasResults = false;
    guidata(hFig, S);
    set(S.statusText, 'String', 'Reset to Figure 37 / Ref [27] defaults. Click SIMULATE to run.');
end

function onSimulateClick(hObj, ~)
    hFig = ancestor(hObj, 'figure');
    S = guidata(hFig);
    try
        p = readParamsFromUI(S);
    catch ME
        errordlg(ME.message, 'Input Error');
        return;
    end

    set(S.statusText, 'String', 'Simulating Figure 37 circuit dynamics & generating PDF comparisons...');
    drawnow;

    % 1. Run primary switching & startup simulation
    res = runFig37Simulation(p);

    % 2. Run 3-stage dynamic step test (Load step + Renewable drop)
    dyn = runDynamicStepTest(p);

    % 3. Run parametric sweeps (Gain, Efficiency, Battery Power Map)
    param = runParametricAnalysis(p, res);

    % Update schematic with live simulated results
    drawFig37Schematic(S.axCircuit, p, res);

    % Reveal tabGroup ONLY NOW and render all 6 tabs
    set(S.waitPanel, 'Visible', 'off');
    set(S.tabGroup, 'Visible', 'on');
    populateAllTabs(S, p, res, dyn, param);

    S.lastParams = p;
    S.lastRes    = res;
    S.lastDyn    = dyn;
    S.lastParam  = param;
    S.hasResults = true;
    set(S.btnPopOut, 'Enable', 'on');

    if res.Ib_chg >= 0
        batMode = sprintf('Charging +%.2fA', res.Ib_chg);
    else
        batMode = sprintf('Discharging %.2fA', res.Ib_chg);
    end
    set(S.statusText, 'String', sprintf( ...
        'Done: Vo=%.2fV | Io=%.2fA | Po=%.1fW | Eff=%.1f%% | Bat: %s | ZVS: %s', ...
        res.Vo_avg, res.Io_avg, res.Po_avg, res.eff_pct, batMode, res.zvsStatus));
    guidata(hFig, S);
end

function onPopOutClick(hObj, ~)
    hFig = ancestor(hObj, 'figure');
    S = guidata(hFig);
    if ~S.hasResults
        return;
    end
    titles = { ...
        'Fig 37 - Results & Port Waveforms', ...
        'Fig 37 - High-Frequency Switching & ZVS Waveforms', ...
        'Fig 37 - Dynamic Step Response & Parametric Sweeps', ...
        'PDF Table 20 - Partially Isolated MPC Comparison', ...
        'PDF Figs 22 & 34 - Power Loss Analysis', ...
        'PDF Fig 1 & All MPC Categories Comparison'};
    for k = 1:6
        f = figure('Name', titles{k}, 'NumberTitle', 'off', 'Color', [1 1 1], ...
            'Units', 'normalized', 'Position', [0.06+0.02*k 0.08 0.80 0.80]);
        switch k
            case 1, plotTab1Content(f, S.lastParams, S.lastRes);
            case 2, plotTab2Content(f, S.lastParams, S.lastRes);
            case 3, plotTab3Content(f, S.lastParams, S.lastRes, S.lastDyn, S.lastParam);
            case 4, plotTab4Content(f, S.lastParams, S.lastRes);
            case 5, plotTab5Content(f, S.lastParams, S.lastRes);
            case 6, plotTab6Content(f);
        end
    end
end

function onBuildSimulinkClick(hObj, ~)
    hFig = ancestor(hObj, 'figure');
    S = guidata(hFig);
    if ~license('test', 'Simulink') && exist('new_system', 'file') ~= 4
        msgbox('Simulink is not available in this MATLAB installation. All pure-MATLAB simulations and plots are fully functional via the SIMULATE button.', 'Simulink Not Detected');
        return;
    end
    try
        p = readParamsFromUI(S);
        mdl = 'Fig37_FourPort_MPC_Clean';
        if bdIsLoaded(mdl)
            close_system(mdl, 0);
        end
        new_system(mdl);
        open_system(mdl);
        set_param(mdl, 'StopTime', '0.02', 'Solver', 'ode45', 'MaxStep', '1e-5');

        % Clean, non-overlapping Simulink layout using standard built-in blocks
        inNames  = {'Vs', 'Vw', 'Vb', 'D1', 'D2', 'D3', 'n', 'RL'};
        inVals   = [p.Vs, p.Vw, p.Vb, p.D1, p.D2, p.D3, p.n, p.RL];
        for k = 1:numel(inNames)
            y0 = 40 + (k-1)*55;
            blk = [mdl '/' inNames{k}];
            add_block('simulink/Sources/Constant', blk, ...
                'Position', [50 y0 110 y0+30], 'Value', num2str(inVals(k)));
        end

        % Subsystem for Averaged Fig. 37 Plant
        sub = [mdl '/Fig37_Converter_Plant'];
        add_block('simulink/Ports & Subsystems/Subsystem', sub, ...
            'Position', [260 80 430 440]);
        delete_line(sub, 'In1/1', 'Out1/1');
        delete_block([sub '/In1']);
        delete_block([sub '/Out1']);

        for k = 1:numel(inNames)
            add_block('simulink/Ports & Subsystems/In1', [sub '/' inNames{k}], ...
                'Position', [40 40+(k-1)*55 70 55+(k-1)*55]);
            add_line(mdl, [inNames{k} '/1'], ['Fig37_Converter_Plant/' num2str(k)], 'autorouting', 'on');
        end
        outNames = {'Vo', 'Io', 'Po'};
        for k = 1:numel(outNames)
            add_block('simulink/Ports & Subsystems/Out1', [sub '/' outNames{k}], ...
                'Position', [620 80+(k-1)*100 650 95+(k-1)*100]);
        end

        % Build clean averaged equation: Vrec = n*(Vb*D1 + (Vs-Vb)*D2 + (Vw-Vb)*D3)
        add_block('simulink/User-Defined Functions/Fcn', [sub '/Vrec_Avg_Law'], ...
            'Position', [180 120 350 170], ...
            'Expr', 'u(7)*(u(3)*u(4) + (u(1)-u(3))*u(5) + (u(2)-u(3))*u(6))');
        add_block('simulink/Signal Routing/Mux', [sub '/MuxIn'], ...
            'Inputs', '8', 'Position', [120 50 130 430]);
        for k = 1:8
            add_line(sub, [inNames{k} '/1'], ['MuxIn/' num2str(k)], 'autorouting', 'on');
        end
        add_line(sub, 'MuxIn/1', 'Vrec_Avg_Law/1', 'autorouting', 'on');

        % Output RLC filter: L_o * dIo/dt = Vrec - Vo - rL*Io; C_o * dVo/dt = Io - Vo/RL
        Lo = p.Lo_uH*1e-6; Co = p.Co_uF*1e-6;
        add_block('simulink/Math Operations/Sum', [sub '/Sum_V'], ...
            'Inputs', '+--', 'Position', [380 135 410 175]);
        add_block('simulink/Math Operations/Gain', [sub '/Inv_Lo'], ...
            'Gain', num2str(1/Lo), 'Position', [435 135 475 175]);
        add_block('simulink/Continuous/Integrator', [sub '/Int_Io'], ...
            'Position', [500 135 530 175]);
        add_block('simulink/Math Operations/Gain', [sub '/rL_Drop'], ...
            'Gain', num2str(p.rL), 'Orientation', 'left', 'Position', [435 215 475 245]);

        add_block('simulink/Math Operations/Sum', [sub '/Sum_I'], ...
            'Inputs', '+-', 'Position', [380 285 410 325]);
        add_block('simulink/Math Operations/Gain', [sub '/Inv_Co'], ...
            'Gain', num2str(1/Co), 'Position', [435 285 475 325]);
        add_block('simulink/Continuous/Integrator', [sub '/Int_Vo'], ...
            'Position', [500 285 530 325]);
        add_block('simulink/Math Operations/Divide', [sub '/Load_I'], ...
            'Position', [435 370 475 410]);
        add_block('simulink/Math Operations/Product', [sub '/Calc_Po'], ...
            'Position', [560 280 595 320]);

        add_line(sub, 'Vrec_Avg_Law/1', 'Sum_V/1', 'autorouting', 'on');
        add_line(sub, 'Sum_V/1', 'Inv_Lo/1', 'autorouting', 'on');
        add_line(sub, 'Inv_Lo/1', 'Int_Io/1', 'autorouting', 'on');
        add_line(sub, 'Int_Io/1', 'rL_Drop/1', 'autorouting', 'on');
        add_line(sub, 'rL_Drop/1', 'Sum_V/3', 'autorouting', 'on');
        add_line(sub, 'Int_Vo/1', 'Sum_V/2', 'autorouting', 'on');

        add_line(sub, 'Int_Io/1', 'Sum_I/1', 'autorouting', 'on');
        add_line(sub, 'Sum_I/1', 'Inv_Co/1', 'autorouting', 'on');
        add_line(sub, 'Inv_Co/1', 'Int_Vo/1', 'autorouting', 'on');
        add_line(sub, 'Int_Vo/1', 'Load_I/1', 'autorouting', 'on');
        add_line(sub, 'RL/1', 'Load_I/2', 'autorouting', 'on');
        add_line(sub, 'Load_I/1', 'Sum_I/2', 'autorouting', 'on');

        add_line(sub, 'Int_Vo/1', 'Vo/1', 'autorouting', 'on');
        add_line(sub, 'Int_Io/1', 'Io/1', 'autorouting', 'on');
        add_line(sub, 'Int_Vo/1', 'Calc_Po/1', 'autorouting', 'on');
        add_line(sub, 'Int_Io/1', 'Calc_Po/2', 'autorouting', 'on');
        add_line(sub, 'Calc_Po/1', 'Po/1', 'autorouting', 'on');

        % Top-level Displays & Scope cleanly spaced on right
        dispY = [110 230 350];
        for k = 1:3
            add_block('simulink/Sinks/Display', [mdl '/' outNames{k} '_Display'], ...
                'Position', [560 dispY(k) 660 dispY(k)+35]);
            add_line(mdl, ['Fig37_Converter_Plant/' num2str(k)], [outNames{k} '_Display/1'], 'autorouting', 'on');
        end
        add_block('simulink/Sinks/Scope', [mdl '/Output_Scope'], ...
            'NumInputPorts', '3', 'Position', [740 160 800 320]);
        for k = 1:3
            add_line(mdl, ['Fig37_Converter_Plant/' num2str(k)], ['Output_Scope/' num2str(k)], 'autorouting', 'on');
        end

        sim(mdl);
        set(S.statusText, 'String', sprintf('Clean Simulink model "%s" built and simulated!', mdl));
    catch ME
        errordlg(['Simulink build error: ' ME.message], 'Simulink');
    end
end

% =========================================================================
% CORE CIRCUIT SOLVER: FIGURE 37 (6-STATE RK4 + CLOSED-LOOP PI)
% =========================================================================
function res = runFig37Simulation(p)
    fs   = p.fs_kHz * 1e3;
    Ts   = 1 / fs;
    Lm   = p.Lm_uH * 1e-6;
    Lo   = p.Lo_uH * 1e-6;
    Co   = p.Co_uF * 1e-6;
    Cb   = p.Cb_uF * 1e-6;
    Cs   = p.Cs_uF * 1e-6;
    Cw   = p.Cw_uF * 1e-6;
    Rb   = p.Rb;
    RL   = p.RL;
    n    = p.n;
    Ron  = p.Ron;
    rL   = p.rL;

    % Determine simulation duration: enough cycles for full LC settling
    tau_lc = sqrt(Lo * Co);
    T_sim  = max(0.015, min(0.040, 18 * tau_lc));
    Ncyc   = round(T_sim * fs);
    Ncyc   = max(600, min(3500, Ncyc));
    Nsub   = 24;
    dt     = Ts / Nsub;

    % Initial states (zero output startup to show transient settling)
    iLm = -0.5 * (p.Ipv / max(0.05, p.D2));
    iLo = 0.0;
    vCo = 0.0;
    vCb = p.Vb;
    vCs = p.Vs;
    vCw = p.Vw;

    D1 = p.D1; D2 = p.D2; D3 = p.D3;
    int1 = D1; int2 = D2; int3 = D3;

    % Scaled PI gains across 40W to 1kW operating regimes
    Io_nom = p.Vo_ref / RL;
    kp1 = 0.012 * (12.0 / p.Vo_ref);
    ki1 = 22.0  * (12.0 / p.Vo_ref) * (fs / 100e3);
    kp2 = 0.008 * (35.0 / p.Vs) * (1.2 / max(0.3, p.Ipv));
    ki2 = 12.0  * (35.0 / p.Vs) * (1.2 / max(0.3, p.Ipv)) * (fs / 100e3);
    kp3 = 0.008 * (28.0 / p.Vw) * (1.0 / max(0.3, p.Iw));
    ki3 = 12.0  * (28.0 / p.Vw) * (1.0 / max(0.3, p.Iw)) * (fs / 100e3);

    % Cycle-averaged trace storage
    t_cyc   = zeros(1, Ncyc);
    vo_cyc  = zeros(1, Ncyc);
    io_cyc  = zeros(1, Ncyc);
    ilo_cyc = zeros(1, Ncyc);
    vcb_cyc = zeros(1, Ncyc);
    vcs_cyc = zeros(1, Ncyc);
    vcw_cyc = zeros(1, Ncyc);
    ps_cyc  = zeros(1, Ncyc);
    pw_cyc  = zeros(1, Ncyc);
    pb_cyc  = zeros(1, Ncyc);
    po_cyc  = zeros(1, Ncyc);
    ib_cyc  = zeros(1, Ncyc);
    d1_cyc  = zeros(1, Ncyc);

    % Accumulators for final steady-state cycle
    lastN = 3;
    Nzoom = lastN * 80;
    tz = zeros(1, Nzoom);
    g1z = zeros(1, Nzoom); g2z = zeros(1, Nzoom); g3z = zeros(1, Nzoom); g4z = zeros(1, Nzoom);
    vpz = zeros(1, Nzoom); vrz = zeros(1, Nzoom);
    ilmz = zeros(1, Nzoom); ipriz = zeros(1, Nzoom);
    iloz = zeros(1, Nzoom); vcoz = zeros(1, Nzoom);

    ss_vo = 0; ss_io = 0; ss_is = 0; ss_iw = 0; ss_ib = 0; ss_ilm = 0;
    ss_ipri2 = 0; ss_ilo2 = 0; ss_vcb = 0; ss_vcs = 0; ss_vcw = 0;
    ss_count = 0;
    ilo_min = inf; ilo_max = -inf; vco_min = inf; vco_max = -inf;

    for c = 1:Ncyc
        if p.closedLoop
            e1 = p.Vo_ref - vCo;
            int1 = min(0.68, max(0.04, int1 + ki1 * e1 * Ts));
            D1 = min(0.75, max(0.04, kp1 * e1 + int1));

            e2 = vCs - p.Vs;
            int2 = min(0.45, max(0.02, int2 + ki2 * e2 * Ts));
            D2 = min(0.45, max(0.02, kp2 * e2 + int2));

            e3 = vCw - p.Vw;
            int3 = min(0.45, max(0.02, int3 + ki3 * e3 * Ts));
            D3 = min(0.45, max(0.02, kp3 * e3 + int3));

            tot = D1 + D2 + D3;
            if tot > 0.96
                sc = 0.96 / tot;
                D1 = D1 * sc; D2 = D2 * sc; D3 = D3 * sc;
            end
        end

        nsub_this = Nsub;
        if c > Ncyc - lastN
            nsub_this = 80;
        end
        dt_this = Ts / nsub_this;

        sum_vo = 0; sum_ilo = 0; sum_is = 0; sum_iw = 0; sum_ib = 0;
        for s = 1:nsub_this
            phi = (s - 0.5) / nsub_this;
            [k1, aux1] = fig37Deriv(iLm, iLo, vCo, vCb, vCs, vCw, phi, D1, D2, D3, p);
            [k2, ~]    = fig37Deriv(iLm+0.5*dt_this*k1(1), iLo+0.5*dt_this*k1(2), vCo+0.5*dt_this*k1(3), ...
                                    vCb+0.5*dt_this*k1(4), vCs+0.5*dt_this*k1(5), vCw+0.5*dt_this*k1(6), phi, D1, D2, D3, p);
            [k3, ~]    = fig37Deriv(iLm+0.5*dt_this*k2(1), iLo+0.5*dt_this*k2(2), vCo+0.5*dt_this*k2(3), ...
                                    vCb+0.5*dt_this*k2(4), vCs+0.5*dt_this*k2(5), vCw+0.5*dt_this*k2(6), phi, D1, D2, D3, p);
            [k4, ~]    = fig37Deriv(iLm+dt_this*k3(1), iLo+dt_this*k3(2), vCo+dt_this*k3(3), ...
                                    vCb+dt_this*k3(4), vCs+dt_this*k3(5), vCw+dt_this*k3(6), phi, D1, D2, D3, p);

            iLm = iLm + dt_this * (k1(1) + 2*k2(1) + 2*k3(1) + k4(1)) / 6;
            iLo = iLo + dt_this * (k1(2) + 2*k2(2) + 2*k3(2) + k4(2)) / 6;
            vCo = vCo + dt_this * (k1(3) + 2*k2(3) + 2*k3(3) + k4(3)) / 6;
            vCb = vCb + dt_this * (k1(4) + 2*k2(4) + 2*k3(4) + k4(4)) / 6;
            vCs = vCs + dt_this * (k1(5) + 2*k2(5) + 2*k3(5) + k4(5)) / 6;
            vCw = vCw + dt_this * (k1(6) + 2*k2(6) + 2*k3(6) + k4(6)) / 6;

            ib_inst = (vCb - p.Vb) / Rb;
            sum_vo  = sum_vo  + vCo;
            sum_ilo = sum_ilo + iLo;
            sum_is  = sum_is  + aux1.is_sw;
            sum_iw  = sum_iw  + aux1.iw_sw;
            sum_ib  = sum_ib  + ib_inst;

            if c > Ncyc - lastN
                idxz = (c - (Ncyc - lastN) - 1) * 80 + s;
                tz(idxz)    = ((c - 1) + phi) * Ts;
                g1z(idxz)   = double(phi < D1);
                g2z(idxz)   = double(phi >= D1 && phi < D1 + D2);
                g3z(idxz)   = double(phi >= D1 + D2 && phi < D1 + D2 + D3);
                g4z(idxz)   = double(phi >= D1 + D2 + D3);
                vpz(idxz)   = aux1.vp;
                vrz(idxz)   = aux1.vrec;
                ilmz(idxz)  = iLm;
                ipriz(idxz) = aux1.ipri;
                iloz(idxz)  = iLo;
                vcoz(idxz)  = vCo;

                if c == Ncyc
                    ss_vo    = ss_vo + vCo;
                    ss_io    = ss_io + (vCo / RL);
                    ss_is    = ss_is + aux1.is_sw;
                    ss_iw    = ss_iw + aux1.iw_sw;
                    ss_ib    = ss_ib + ib_inst;
                    ss_ilm   = ss_ilm + iLm;
                    ss_vcb   = ss_vcb + vCb;
                    ss_vcs   = ss_vcs + vCs;
                    ss_vcw   = ss_vcw + vCw;
                    ss_ipri2 = ss_ipri2 + aux1.ipri^2;
                    ss_ilo2  = ss_ilo2  + iLo^2;
                    ss_count = ss_count + 1;
                    ilo_min = min(ilo_min, iLo); ilo_max = max(ilo_max, iLo);
                    vco_min = min(vco_min, vCo); vco_max = max(vco_max, vCo);
                end
            end
        end

        t_cyc(c)   = c * Ts;
        vo_cyc(c)  = sum_vo / nsub_this;
        ilo_cyc(c) = sum_ilo / nsub_this;
        io_cyc(c)  = vo_cyc(c) / RL;
        vcb_cyc(c) = vCb;
        vcs_cyc(c) = vCs;
        vcw_cyc(c) = vCw;
        ib_cyc(c)  = sum_ib / nsub_this;
        ps_cyc(c)  = vCs * (sum_is / nsub_this);
        pw_cyc(c)  = vCw * (sum_iw / nsub_this);
        pb_cyc(c)  = p.Vb * ib_cyc(c);
        po_cyc(c)  = vo_cyc(c) * io_cyc(c);
        d1_cyc(c)  = D1;
    end

    % Steady-state metrics
    res.t_ms     = t_cyc * 1e3;
    res.vo_cyc   = vo_cyc;
    res.io_cyc   = io_cyc;
    res.ilo_cyc  = ilo_cyc;
    res.vcb_cyc  = vcb_cyc;
    res.vcs_cyc  = vcs_cyc;
    res.vcw_cyc  = vcw_cyc;
    res.ib_cyc   = ib_cyc;
    res.ps_cyc   = ps_cyc;
    res.pw_cyc   = pw_cyc;
    res.pb_cyc   = pb_cyc;
    res.po_cyc   = po_cyc;
    res.d1_cyc   = d1_cyc;

    res.tz_us    = (tz - tz(1)) * 1e6;
    res.g1z = g1z; res.g2z = g2z; res.g3z = g3z; res.g4z = g4z;
    res.vpz = vpz; res.vrz = vrz; res.ilmz = ilmz; res.ipriz = ipriz;
    res.iloz = iloz; res.vcoz = vcoz;

    res.Vo_avg   = ss_vo / ss_count;
    res.Io_avg   = ss_io / ss_count;
    res.Po_avg   = res.Vo_avg * res.Io_avg;
    res.Is_avg   = ss_is / ss_count;
    res.Iw_avg   = ss_iw / ss_count;
    res.Ib_chg   = ss_ib / ss_count;
    res.ILm_avg  = ss_ilm / ss_count;
    res.Vcb_avg  = ss_vcb / ss_count;
    res.Vcs_avg  = ss_vcs / ss_count;
    res.Vcw_avg  = ss_vcw / ss_count;
    res.D1_ss    = D1;
    res.D2_ss    = D2;
    res.D3_ss    = D3;
    res.D4_ss    = max(0, 1 - D1 - D2 - D3);

    res.Ps_avg   = res.Vcs_avg * res.Is_avg;
    res.Pw_avg   = res.Vcw_avg * res.Iw_avg;
    res.Pb_avg   = p.Vb * res.Ib_chg;

    res.Vo_theory = n * (res.Vcb_avg*D1 + (res.Vcs_avg - res.Vcb_avg)*D2 + (res.Vcw_avg - res.Vcb_avg)*D3);
    res.dVo_mV    = (vco_max - vco_min) * 1e3;
    res.dILo_A    = ilo_max - ilo_min;

    % Component Loss Breakdown & ZVS Energy Boundary (Ref. [27])
    Ipri_rms = sqrt(ss_ipri2 / ss_count);
    Ilo_rms  = sqrt(ss_ilo2  / ss_count);
    P_cond_sw = Ipri_rms^2 * Ron + Ilo_rms^2 * Ron;
    P_ind     = Ilo_rms^2 * rL;
    P_diode   = 0.45 * abs(res.Iw_avg) * D3;
    P_batR    = res.Ib_chg^2 * Rb;
    P_core    = 0.008 * res.Po_avg; % HFT core + winding AC loss

    % ZVS boundary check: 0.5*Llk*(|IM| + n*Io)^2 vs Coss energy
    Llk  = 0.04 * Lm;
    Coss = 180e-12;
    E_ind = 0.5 * Llk * (abs(res.ILm_avg) + n * res.Io_avg)^2;
    E_cap = 2*Coss*p.Vb^2 + Coss*p.Vs*p.Vb + Coss*p.Vw*p.Vb;
    res.E_zvs_ind_uJ = E_ind * 1e6;
    res.E_zvs_cap_uJ = E_cap * 1e6;
    if E_ind > E_cap
        res.zvsStatus = 'Full ZVS';
        P_sw = 0.15 * (0.5 * Coss * (p.Vs^2) * fs);
    else
        res.zvsStatus = 'Partial ZVS';
        P_sw = 0.5 * Coss * (p.Vs^2) * fs + 0.015 * res.Po_avg;
    end

    res.P_cond  = P_cond_sw + P_batR;
    res.P_ind   = P_ind;
    res.P_diode = P_diode;
    res.P_sw    = P_sw;
    res.P_xfmr  = P_core;
    res.P_loss  = res.P_cond + res.P_ind + res.P_diode + res.P_sw + res.P_xfmr;

    % System efficiency: useful power delivered (Load + Battery charging if > 0) / Total supplied
    P_useful = res.Po_avg + max(0, res.Pb_avg);
    P_supply = max(1e-3, P_useful + res.P_loss);
    res.eff_pct = min(99.2, 100 * P_useful / P_supply);
    if Io_nom <= 0, res.eff_pct = 95.0; end
end

function [dy, aux] = fig37Deriv(iLm, iLo, vCo, vCb, vCs, vCw, phi, D1, D2, D3, p)
    Lm = p.Lm_uH * 1e-6;
    Lo = p.Lo_uH * 1e-6;
    Co = p.Co_uF * 1e-6;
    Cb = p.Cb_uF * 1e-6;
    Cs = p.Cs_uF * 1e-6;
    Cw = p.Cw_uF * 1e-6;
    n  = p.n;
    Ron = p.Ron;

    if phi < D1
        ipri  = iLm + n * iLo;
        vp    = vCb - ipri * Ron;
        vrec  = n * vp - iLo * Ron;
        icb   = -ipri;
        is_sw = 0.0;
        iw_sw = 0.0;
    elseif phi < D1 + D2
        ipri  = iLm - n * iLo;
        vp    = -(vCs - vCb) - ipri * Ron;
        vrec  = n * abs(vp) - iLo * Ron;
        is_sw = (n * iLo - iLm);
        iw_sw = 0.0;
        icb   = is_sw;
    elseif phi < D1 + D2 + D3
        ipri  = iLm - n * iLo;
        vp    = -(vCw - vCb) - ipri * Ron;
        vrec  = n * abs(vp) - iLo * Ron;
        is_sw = 0.0;
        iw_sw = (n * iLo - iLm);
        icb   = iw_sw;
    else
        ipri  = iLm;
        vp    = 0.0;
        vrec  = -iLo * Ron;
        icb   = 0.0;
        is_sw = 0.0;
        iw_sw = 0.0;
    end

    diLm = vp / Lm;
    diLo = (vrec - vCo - iLo * p.rL) / Lo;
    dvCo = (iLo - vCo / p.RL) / Co;
    dvCb = ((p.Vb - vCb) / p.Rb + icb) / Cb;
    dvCs = (p.Ipv - is_sw) / Cs;
    dvCw = (p.Iw - iw_sw) / Cw;

    dy = [diLm, diLo, dvCo, dvCb, dvCs, dvCw];
    aux.vp = vp; aux.vrec = vrec; aux.ipri = ipri;
    aux.is_sw = is_sw; aux.iw_sw = iw_sw;
end

% =========================================================================
% 3-STAGE DYNAMIC STEP TEST (LOAD STEP + RENEWABLE DROP)
% =========================================================================
function dyn = runDynamicStepTest(p)
    fs = p.fs_kHz * 1e3;
    Ts = 1 / fs;
    Ncyc = 3000;
    Nsub = 16;
    dt   = Ts / Nsub;

    iLm = -0.5 * (p.Ipv / max(0.05, p.D2));
    iLo = p.Vo_ref / p.RL;
    vCo = p.Vo_ref;
    vCb = p.Vb; vCs = p.Vs; vCw = p.Vw;
    D1 = p.D1; D2 = p.D2; D3 = p.D3;
    int1 = D1; int2 = D2; int3 = D3;

    kp1 = 0.015 * (12.0 / p.Vo_ref);
    ki1 = 25.0  * (12.0 / p.Vo_ref) * (fs / 100e3);
    kp2 = 0.008 * (35.0 / p.Vs) * (1.2 / max(0.3, p.Ipv));
    ki2 = 12.0  * (35.0 / p.Vs) * (1.2 / max(0.3, p.Ipv)) * (fs / 100e3);
    kp3 = 0.008 * (28.0 / p.Vw) * (1.0 / max(0.3, p.Iw));
    ki3 = 12.0  * (28.0 / p.Vw) * (1.0 / max(0.3, p.Iw)) * (fs / 100e3);

    t_ms = zeros(1, Ncyc);
    vo   = zeros(1, Ncyc);
    ps   = zeros(1, Ncyc);
    pw   = zeros(1, Ncyc);
    pb   = zeros(1, Ncyc);
    po   = zeros(1, Ncyc);

    p_step = p;
    for c = 1:Ncyc
        if c >= 1000
            p_step.RL = p.RL * 0.68; % +47% Load Step
        end
        if c >= 2000
            p_step.Ipv = p.Ipv * 0.40; % 60% Solar drop -> Battery discharges
            p_step.Iw  = p.Iw  * 0.40; % 60% Wind drop
        end

        e1 = p_step.Vo_ref - vCo;
        int1 = min(0.68, max(0.04, int1 + ki1 * e1 * Ts));
        D1 = min(0.75, max(0.04, kp1 * e1 + int1));

        e2 = vCs - p_step.Vs;
        int2 = min(0.45, max(0.02, int2 + ki2 * e2 * Ts));
        D2 = min(0.45, max(0.02, kp2 * e2 + int2));

        e3 = vCw - p_step.Vw;
        int3 = min(0.45, max(0.02, int3 + ki3 * e3 * Ts));
        D3 = min(0.45, max(0.02, kp3 * e3 + int3));

        tot = D1 + D2 + D3;
        if tot > 0.96, sc = 0.96 / tot; D1 = D1*sc; D2 = D2*sc; D3 = D3*sc; end

        s_vo = 0; s_is = 0; s_iw = 0; s_ib = 0;
        for s = 1:Nsub
            phi = (s - 0.5) / Nsub;
            [dy, aux] = fig37Deriv(iLm, iLo, vCo, vCb, vCs, vCw, phi, D1, D2, D3, p_step);
            iLm = iLm + dt * dy(1);
            iLo = iLo + dt * dy(2);
            vCo = vCo + dt * dy(3);
            vCb = vCb + dt * dy(4);
            vCs = vCs + dt * dy(5);
            vCw = vCw + dt * dy(6);
            s_vo = s_vo + vCo;
            s_is = s_is + aux.is_sw;
            s_iw = s_iw + aux.iw_sw;
            s_ib = s_ib + (vCb - p_step.Vb) / p_step.Rb;
        end
        t_ms(c) = c * Ts * 1e3;
        vo(c)   = s_vo / Nsub;
        ps(c)   = vCs * (s_is / Nsub);
        pw(c)   = vCw * (s_iw / Nsub);
        pb(c)   = p_step.Vb * (s_ib / Nsub);
        po(c)   = vo(c)^2 / p_step.RL;
    end
    dyn.t_ms = t_ms; dyn.vo = vo;
    dyn.ps = ps; dyn.pw = pw; dyn.pb = pb; dyn.po = po;
    dyn.t_step1 = 1000 * Ts * 1e3;
    dyn.t_step2 = 2000 * Ts * 1e3;
end

% =========================================================================
% PARAMETRIC SWEEPS & EFFICIENCY ANALYSIS
% =========================================================================
function param = runParametricAnalysis(p, res)
    d1_vec = linspace(0.10, 0.50, 41);
    n_list = [0.5, 1.0, 1.5, 2.0];
    gain_mat = zeros(numel(n_list), numel(d1_vec));
    for i = 1:numel(n_list)
        % At Lm volt-sec balance: Vo/Vb = 2 * n * D1
        gain_mat(i, :) = 2 * n_list(i) * d1_vec;
    end
    param.d1_vec   = d1_vec;
    param.n_list   = n_list;
    param.gain_mat = gain_mat;

    % Efficiency vs Load Power (10% to 150% of nominal Po)
    P_nom = max(10, p.Vo_ref^2 / p.RL);
    P_vec = linspace(0.15*P_nom, 1.60*P_nom, 25);
    eff_vec = zeros(size(P_vec));
    for k = 1:numel(P_vec)
        Io_k = P_vec(k) / p.Vo_ref;
        Ipri_k = p.n * Io_k + abs(res.ILm_avg)*0.6;
        Ploss_k = (Ipri_k^2 + Io_k^2)*p.Ron + Io_k^2*p.rL + 0.008*P_vec(k) + res.P_sw + 0.3*res.P_diode;
        eff_vec(k) = 100 * P_vec(k) / (P_vec(k) + Ploss_k);
    end
    param.P_vec   = P_vec;
    param.eff_vec = eff_vec;

    % Battery Power Map vs Solar & Wind Power
    ps_grid = linspace(0, max(50, 1.6*res.Ps_avg), 30);
    pw_grid = linspace(0, max(40, 1.6*res.Pw_avg), 30);
    [PS, PW] = meshgrid(ps_grid, pw_grid);
    PB_map = PS + PW - res.Po_avg - res.P_loss;
    param.ps_grid = ps_grid;
    param.pw_grid = pw_grid;
    param.PB_map  = PB_map;
end

% =========================================================================
% CLEAN SCHEMATIC PLOTTER FOR FIGURE 37
% =========================================================================
function drawFig37Schematic(ax, p, res)
    cla(ax);
    hold(ax, 'on');
    axis(ax, [0 104 4 58]);
    set(ax, 'XTick', [], 'YTick', [], 'Box', 'on', 'Color', [1 1 1], ...
        'XColor', [0.85 0.88 0.92], 'YColor', [0.85 0.88 0.92]);

    cWire = [0.82 0.12 0.12]; % IEEE red wiring matching Fig. 37
    cComp = [0.08 0.12 0.18];

    % --- PORT 1: PV INPUT & Cs ---
    % PV Circle + diode inside
    ang = linspace(0, 2*pi, 60);
    plot(ax, 8 + 3.2*cos(ang), 30 + 3.2*sin(ang), 'Color', cComp, 'LineWidth', 1.6);
    patch(ax, [7.0 9.0 8.0], [31.2 31.2 29.0], [0.2 0.5 0.2], 'EdgeColor', cComp);
    plot(ax, [6.8 9.2], [29.0 29.0], 'Color', cComp, 'LineWidth', 1.4);
    text(ax, 1.5, 29.5, 'PV_{In}', 'FontSize', 8.5, 'FontWeight', 'bold', 'Color', [0.1 0.45 0.15]);
    plot(ax, [8 8 53], [33.2 50 50], 'Color', cWire, 'LineWidth', 1.6); % Top rail
    plot(ax, [8 8 53], [26.8 10 10], 'Color', cWire, 'LineWidth', 1.6); % Bottom GND rail
    drawGroundSymbol(ax, 8, 10);

    % Cs capacitor
    plot(ax, [15 15], [32.5 50], 'Color', cWire, 'LineWidth', 1.5);
    plot(ax, [15 15], [10 27.5], 'Color', cWire, 'LineWidth', 1.5);
    drawCapSymbol(ax, 15, 30, 'v');
    text(ax, 11.2, 30, 'C_S', 'FontSize', 8, 'FontWeight', 'bold');

    % --- PORT 2: WIND INPUT, Cw, D3, S3 ---
    rectangle(ax, 'Position', [21.5 34 3.2 6], 'FaceColor', [0.90 0.96 1], 'EdgeColor', cComp, 'LineWidth', 1.3);
    text(ax, 23.1, 37, 'W', 'FontSize', 8, 'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Color', [0 0.4 0.7]);
    text(ax, 18.2, 32, 'V_{WIND}', 'FontSize', 7.5, 'FontWeight', 'bold', 'Color', [0 0.4 0.7]);
    plot(ax, [23.1 23.1 29], [40 46 46], 'Color', cWire, 'LineWidth', 1.5);
    plot(ax, [23.1 23.1], [34 31], 'Color', cWire, 'LineWidth', 1.5);
    drawGroundSymbol(ax, 23.1, 31);

    % Cw
    plot(ax, [28 28], [39.5 46], 'Color', cWire, 'LineWidth', 1.5);
    plot(ax, [28 28], [31 35.5], 'Color', cWire, 'LineWidth', 1.5);
    drawCapSymbol(ax, 28, 37.5, 'v');
    drawGroundSymbol(ax, 28, 31);
    text(ax, 29.5, 37.5, 'C_W', 'FontSize', 7.8, 'FontWeight', 'bold');

    % D3 (horizontal) -> S3 (vertical)
    plot(ax, [28 32], [46 46], 'Color', cWire, 'LineWidth', 1.5);
    drawDiodeSymbol(ax, 34, 46, 'h');
    text(ax, 34, 48.2, 'D_3', 'FontSize', 8, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
    plot(ax, [36 42 42], [46 46 43.5], 'Color', cWire, 'LineWidth', 1.5);
    drawMosfetSymbol(ax, 42, 40, 'v');
    text(ax, 38.5, 40, 'S_3', 'FontSize', 8, 'FontWeight', 'bold');

    % --- PORT 3: BATTERY V_BATT, Rb, Cb, D4, S4 ---
    plot(ax, [23 23], [10 15.5], 'Color', cWire, 'LineWidth', 1.5);
    plot(ax, [20.5 25.5], [16.5 16.5], 'Color', cComp, 'LineWidth', 2.0);
    plot(ax, [21.5 24.5], [15.5 15.5], 'Color', cComp, 'LineWidth', 1.2);
    text(ax, 17.0, 16, 'V_{BATT}', 'FontSize', 7.5, 'FontWeight', 'bold', 'Color', [0.55 0.25 0]);
    plot(ax, [23 23 26], [16.5 24 24], 'Color', cWire, 'LineWidth', 1.5);
    drawGroundSymbol(ax, 23, 10);

    % Rb
    drawResSymbol(ax, 28.5, 24, 'h');
    text(ax, 28.5, 26.5, 'R_b', 'FontSize', 7.8, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
    plot(ax, [31 35], [24 24], 'Color', cWire, 'LineWidth', 1.5);

    % Cb
    plot(ax, [33 33], [19 24], 'Color', cWire, 'LineWidth', 1.5);
    plot(ax, [33 33], [10 15], 'Color', cWire, 'LineWidth', 1.5);
    drawCapSymbol(ax, 33, 17, 'v');
    text(ax, 34.5, 17, 'C_b', 'FontSize', 7.8, 'FontWeight', 'bold');
    drawGroundSymbol(ax, 33, 10);

    % D4 & S4
    plot(ax, [37 37], [18.5 24], 'Color', cWire, 'LineWidth', 1.5);
    drawDiodeSymbol(ax, 37, 16.5, 'v');
    plot(ax, [37 37], [10 14.5], 'Color', cWire, 'LineWidth', 1.5);
    text(ax, 38.6, 16.5, 'D_4', 'FontSize', 7.8, 'FontWeight', 'bold');

    plot(ax, [35 40], [24 24], 'Color', cWire, 'LineWidth', 1.5);
    drawMosfetSymbol(ax, 43, 24, 'h');
    text(ax, 43, 20.8, 'S_4', 'FontSize', 8, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');

    % --- HALF BRIDGE LEG: S2, S1 ---
    plot(ax, [53 53], [43.5 50], 'Color', cWire, 'LineWidth', 1.6);
    drawMosfetSymbol(ax, 53, 40, 'v');
    text(ax, 49.5, 40, 'S_2', 'FontSize', 8.5, 'FontWeight', 'bold');
    plot(ax, [53 53], [22.5 36.5], 'Color', cWire, 'LineWidth', 1.6);
    drawMosfetSymbol(ax, 53, 19, 'v');
    text(ax, 49.5, 19, 'S_1', 'FontSize', 8.5, 'FontWeight', 'bold');
    plot(ax, [53 53], [10 15.5], 'Color', cWire, 'LineWidth', 1.6);
    drawGroundSymbol(ax, 53, 10);

    % --- TRANSFORMER PRIMARY + Lm ---
    % Top primary wire from S2-S1 midpoint (53, 33) -> (65, 33)
    plot(ax, [53 65], [33 33], 'Color', cWire, 'LineWidth', 1.6);
    plot(ax, 53, 33, 'o', 'MarkerSize', 4, 'MarkerFaceColor', cWire, 'Color', cWire);
    % Bottom primary wire from S4 (46, 24) & S3 (42, 36.5->24) -> (65, 24)
    plot(ax, [42 42 46], [36.5 24 24], 'Color', cWire, 'LineWidth', 1.5);
    plot(ax, [46 65], [24 24], 'Color', cWire, 'LineWidth', 1.6);
    plot(ax, 42, 24, 'o', 'MarkerSize', 4, 'MarkerFaceColor', cWire, 'Color', cWire);

    % Lm shunt inductor
    plot(ax, [59 59], [31.5 33], 'Color', cWire, 'LineWidth', 1.4);
    plot(ax, [59 59], [24 25.5], 'Color', cWire, 'LineWidth', 1.4);
    drawInductorSymbol(ax, 59, 28.5, 'v');
    text(ax, 56.2, 28.5, 'L_m', 'FontSize', 8, 'FontWeight', 'bold');

    % Primary coil + Core + Secondary center-tapped coils
    drawInductorSymbol(ax, 65, 28.5, 'v');
    plot(ax, [67.8 67.8], [16 44], 'Color', cComp, 'LineWidth', 2.0);
    plot(ax, [69.0 69.0], [16 44], 'Color', cComp, 'LineWidth', 2.0);
    text(ax, 68.4, 13.5, '1 : n : n', 'FontSize', 8.5, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');

    % Secondary coils
    drawInductorSymbol(ax, 72, 37, 'v');
    drawInductorSymbol(ax, 72, 22, 'v');
    plot(ax, [72 72], [40 44], 'Color', cWire, 'LineWidth', 1.6);
    plot(ax, [72 72], [25 34], 'Color', cWire, 'LineWidth', 1.6);
    plot(ax, [72 72], [15 19], 'Color', cWire, 'LineWidth', 1.6);
    % Polarity dots
    plot(ax, 63.8, 32.0, 'o', 'MarkerSize', 4, 'MarkerFaceColor', cComp, 'Color', cComp);
    plot(ax, 73.4, 41.5, 'o', 'MarkerSize', 4, 'MarkerFaceColor', cComp, 'Color', cComp);
    plot(ax, 73.4, 26.5, 'o', 'MarkerSize', 4, 'MarkerFaceColor', cComp, 'Color', cComp);

    % --- OUTPUT FILTER (Lo, Co, RL) & SYNC RECTIFIER (S1a, S2a) ---
    plot(ax, [72 75.5], [29.5 29.5], 'Color', cWire, 'LineWidth', 1.6);
    drawInductorSymbol(ax, 78.5, 29.5, 'h');
    text(ax, 78.5, 32.2, 'L_o', 'FontSize', 8, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');

    plot(ax, [81.5 85], [29.5 29.5], 'Color', cWire, 'LineWidth', 1.6);
    drawCapSymbol(ax, 87, 29.5, 'h');
    text(ax, 87, 26.2, 'C_o', 'FontSize', 8, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
    plot(ax, [89 96], [29.5 29.5], 'Color', cWire, 'LineWidth', 1.6);

    % Load RL across Co
    plot(ax, [84 84 90 90], [29.5 34.5 34.5 29.5], 'Color', cWire, 'LineWidth', 1.2);
    drawResSymbol(ax, 87, 34.5, 'h');
    text(ax, 87, 37.2, 'R_L / V_o', 'FontSize', 7.8, 'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Color', [0.05 0.35 0.70]);

    % Secondary Switches S1a, S2a
    plot(ax, [72 96 96], [44 44 41.5], 'Color', cWire, 'LineWidth', 1.6);
    drawMosfetSymbol(ax, 96, 38, 'v');
    text(ax, 99.5, 38, 'S_{1a}', 'FontSize', 8, 'FontWeight', 'bold');
    plot(ax, [96 96], [24.5 34.5], 'Color', cWire, 'LineWidth', 1.6);
    drawMosfetSymbol(ax, 96, 21, 'v');
    text(ax, 99.5, 21, 'S_{2a}', 'FontSize', 8, 'FontWeight', 'bold');
    plot(ax, [72 96 96], [15 15 17.5], 'Color', cWire, 'LineWidth', 1.6);
    drawGroundSymbol(ax, 92, 29.5);

    % --- LIVE PARAMETER / OUTPUT BADGES ---
    if isempty(res)
        hdrStr = sprintf('Inputs: V_s=%.1fV | V_w=%.1fV | V_b=%.1fV | n=%.2g | f_s=%.0fkHz | R_L=%.2f\\Omega', ...
            p.Vs, p.Vw, p.Vb, p.n, p.fs_kHz, p.RL);
        subStr = 'Click SIMULATE to compute steady-state outputs, efficiency & all graphs';
        badgeCol = [0.93 0.96 1.0];
    else
        hdrStr = sprintf('V_o = %.2f V  |  I_o = %.2f A  |  P_o = %.1f W  |  \\eta = %.1f%% (%s)', ...
            res.Vo_avg, res.Io_avg, res.Po_avg, res.eff_pct, res.zvsStatus);
        subStr = sprintf('P_s=%.1fW | P_w=%.1fW | P_b=%.1fW (%+.2fA) | D=(%.3f, %.3f, %.3f)', ...
            res.Ps_avg, res.Pw_avg, res.Pb_avg, res.Ib_chg, res.D1_ss, res.D2_ss, res.D3_ss);
        badgeCol = [0.90 0.98 0.92];
    end
    rectangle(ax, 'Position', [1 51.5 102 5.6], 'FaceColor', badgeCol, 'EdgeColor', [0.55 0.68 0.85], 'LineWidth', 1.1);
    text(ax, 52, 55.3, hdrStr, 'FontSize', 8.4, 'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Color', [0.05 0.22 0.45]);
    text(ax, 52, 52.8, subStr, 'FontSize', 7.8, 'HorizontalAlignment', 'center', 'Color', [0.15 0.30 0.18]);
    hold(ax, 'off');
end

function drawMosfetSymbol(ax, x, y, orient)
    c = [0.08 0.12 0.18];
    ang = linspace(0, 2*pi, 40);
    if orient == 'v'
        plot(ax, x + 2.1*cos(ang), y + 2.1*sin(ang), 'Color', c, 'LineWidth', 1.2);
        plot(ax, [x-1.0 x-1.0], [y-1.4 y+1.4], 'Color', c, 'LineWidth', 1.5);
        plot(ax, [x-1.0 x-2.2], [y-1.0 y-1.0], 'Color', c, 'LineWidth', 1.2); % Gate
        plot(ax, [x-0.3 x-0.3], [y-1.2 y+1.2], 'Color', c, 'LineWidth', 1.2);
        plot(ax, [x-0.3 x+0.8 x+0.8], [y+1.0 y+1.0 y+3.5], 'Color', c, 'LineWidth', 1.2);
        plot(ax, [x-0.3 x+0.8 x+0.8], [y-1.0 y-1.0 y-3.5], 'Color', c, 'LineWidth', 1.2);
        % Body diode
        plot(ax, [x+0.8 x+1.7 x+1.7 x+0.8], [y-1.2 y-1.2 y+1.2 y+1.2], 'Color', c, 'LineWidth', 0.9);
        patch(ax, [x+1.35 x+2.05 x+1.7], [y-0.4 y-0.4 y+0.4], c, 'EdgeColor', c);
    else
        plot(ax, x + 2.1*cos(ang), y + 2.1*sin(ang), 'Color', c, 'LineWidth', 1.2);
        plot(ax, [x-1.4 x+1.4], [y-1.0 y-1.0], 'Color', c, 'LineWidth', 1.5);
        plot(ax, [x-1.0 x-1.0], [y-1.0 y-2.2], 'Color', c, 'LineWidth', 1.2);
        plot(ax, [x-1.2 x+1.2], [y-0.3 y-0.3], 'Color', c, 'LineWidth', 1.2);
        plot(ax, [x-1.0 x-1.0 x-3.0], [y-0.3 y+0.5 y+0.5], 'Color', c, 'LineWidth', 1.2);
        plot(ax, [x+1.0 x+1.0 x+3.0], [y-0.3 y+0.5 y+0.5], 'Color', c, 'LineWidth', 1.2);
    end
end

function drawDiodeSymbol(ax, x, y, orient)
    c = [0.08 0.12 0.18];
    if orient == 'h'
        patch(ax, [x-1.4 x-1.4 x+0.8], [y-1.2 y+1.2 y], c, 'EdgeColor', c);
        plot(ax, [x+0.8 x+0.8], [y-1.3 y+1.3], 'Color', c, 'LineWidth', 1.8);
        plot(ax, [x-2.0 x-1.4], [y y], 'Color', c, 'LineWidth', 1.4);
        plot(ax, [x+0.8 x+2.0], [y y], 'Color', c, 'LineWidth', 1.4);
    else
        patch(ax, [x-1.2 x+1.2 x], [y-1.0 y-1.0 y+1.0], c, 'EdgeColor', c);
        plot(ax, [x-1.3 x+1.3], [y+1.0 y+1.0], 'Color', c, 'LineWidth', 1.8);
        plot(ax, [x x], [y-2.0 y-1.0], 'Color', c, 'LineWidth', 1.4);
        plot(ax, [x x], [y+1.0 y+2.0], 'Color', c, 'LineWidth', 1.4);
    end
end

function drawInductorSymbol(ax, x, y, orient)
    c = [0.08 0.12 0.18];
    t = linspace(0, pi, 20);
    if orient == 'h'
        for k = 0:2
            cx = x - 2.0 + k*2.0;
            plot(ax, cx + 1.0*cos(t), y + 1.2*sin(t), 'Color', c, 'LineWidth', 1.5);
        end
    else
        for k = 0:2
            cy = y - 2.0 + k*2.0;
            plot(ax, x - 1.2*sin(t), cy + 1.0*cos(t), 'Color', c, 'LineWidth', 1.5);
        end
    end
end

function drawCapSymbol(ax, x, y, orient)
    c = [0.08 0.12 0.18];
    if orient == 'v'
        plot(ax, [x-2.0 x+2.0], [y+0.6 y+0.6], 'Color', c, 'LineWidth', 2.0);
        plot(ax, [x-2.0 x+2.0], [y-0.6 y-0.6], 'Color', c, 'LineWidth', 2.0);
        plot(ax, [x x], [y+0.6 y+2.5], 'Color', c, 'LineWidth', 1.4);
        plot(ax, [x x], [y-2.5 y-0.6], 'Color', c, 'LineWidth', 1.4);
    else
        plot(ax, [x-0.6 y; x-0.6 y+4]', [0 0]); % dummy avoided
        plot(ax, [x-0.6 x-0.6], [y-1.8 y+1.8], 'Color', c, 'LineWidth', 2.0);
        plot(ax, [x+0.6 x+0.6], [y-1.8 y+1.8], 'Color', c, 'LineWidth', 2.0);
        plot(ax, [x-2.0 x-0.6], [y y], 'Color', c, 'LineWidth', 1.4);
        plot(ax, [x+0.6 x+2.0], [y y], 'Color', c, 'LineWidth', 1.4);
    end
end

function drawResSymbol(ax, x, y, ~)
    c = [0.08 0.12 0.18];
    xs = x + [-2.5 -1.8 -1.2 -0.6 0 0.6 1.2 1.8 2.5];
    ys = y + [0 0 0.9 -0.9 0.9 -0.9 0.9 0 0];
    plot(ax, xs, ys, 'Color', c, 'LineWidth', 1.5);
end

function drawGroundSymbol(ax, x, y)
    c = [0.75 0.10 0.10];
    plot(ax, [x x], [y y-1.5], 'Color', c, 'LineWidth', 1.4);
    plot(ax, [x-1.8 x+1.8], [y-1.5 y-1.5], 'Color', c, 'LineWidth', 1.5);
    plot(ax, [x-1.1 x+1.1], [y-2.2 y-2.2], 'Color', c, 'LineWidth', 1.3);
    plot(ax, [x-0.5 x+0.5], [y-2.9 y-2.9], 'Color', c, 'LineWidth', 1.1);
end

% =========================================================================
% TAB POPULATION & PLOTTING FUNCTIONS
% =========================================================================
function populateAllTabs(S, p, res, dyn, param)
    for k = 1:6
        delete(get(S.tabs(k), 'Children'));
    end
    plotTab1Content(S.tabs(1), p, res);
    plotTab2Content(S.tabs(2), p, res);
    plotTab3Content(S.tabs(3), p, res, dyn, param);
    plotTab4Content(S.tabs(4), p, res);
    plotTab5Content(S.tabs(5), p, res);
    plotTab6Content(S.tabs(6));
end

function plotTab1Content(parent, p, res)
    % Input/Output Summary Table at Top
    if res.Ib_chg >= 0
        batStr = sprintf('Charging (+%.2f A / +%.2f W)', res.Ib_chg, res.Pb_avg);
    else
        batStr = sprintf('Discharging (%.2f A / %.2f W)', res.Ib_chg, res.Pb_avg);
    end
    tData = { ...
        'Solar Input (Vs / Is / Ps)', sprintf('%.2f V (ref %.1f V)', res.Vcs_avg, p.Vs), sprintf('%.3f A', res.Is_avg), sprintf('%.2f W', res.Ps_avg), 'Ref [27]: 30-40 V, <=1.5 A'; ...
        'Wind Input (Vw / Iw / Pw)',  sprintf('%.2f V (ref %.1f V)', res.Vcw_avg, p.Vw), sprintf('%.3f A', res.Iw_avg), sprintf('%.2f W', res.Pw_avg), 'Ref [27]: 20-30 V, <=1.5 A'; ...
        'Battery Port (Vb / Ib / Pb)',sprintf('%.2f V (nom %.1f V)', res.Vcb_avg, p.Vb), sprintf('%+.3f A', res.Ib_chg), batStr, 'Ref [27]: 12-18 V, +-3 A'; ...
        'Output Load (Vo / Io / Po)', sprintf('%.2f V (theory %.2f V)', res.Vo_avg, res.Vo_theory), sprintf('%.3f A', res.Io_avg), sprintf('%.2f W', res.Po_avg), sprintf('Ref [27]: %.1f V, %.2f A', p.Vo_ref, p.Vo_ref/p.RL); ...
        'Duty & Efficiency', sprintf('D=(%.3f, %.3f, %.3f)', res.D1_ss, res.D2_ss, res.D3_ss), sprintf('Ripple: %.1f mV', res.dVo_mV), sprintf('Eff: %.2f %%', res.eff_pct), sprintf('Loss: %.2f W (%s)', res.P_loss, res.zvsStatus)};

    uitable('Parent', parent, 'Units', 'normalized', 'Position', [0.02 0.72 0.96 0.26], ...
        'Data', tData, ...
        'ColumnName', {'Port / Metric', 'Voltage / Duty', 'Current / Ripple', 'Power / Eff.', 'PDF & Ref [27] Spec'}, ...
        'ColumnWidth', {165, 165, 110, 175, 185}, 'FontSize', 8.5);

    % 2x2 Port Waveforms
    ax1 = axes('Parent', parent, 'Units', 'normalized', 'Position', [0.07 0.41 0.40 0.25]);
    plot(ax1, res.t_ms, res.vo_cyc, 'b-', 'LineWidth', 1.8); hold(ax1, 'on');
    plot(ax1, [res.t_ms(1) res.t_ms(end)], [p.Vo_ref p.Vo_ref], 'r--', 'LineWidth', 1.3);
    grid(ax1, 'on'); title(ax1, 'Output Voltage v_o(t) vs Reference', 'FontSize', 9.5);
    xlabel(ax1, 'Time (ms)', 'FontSize', 8.5); ylabel(ax1, 'Voltage (V)', 'FontSize', 8.5);
    legend(ax1, {'Simulated v_o', sprintf('Target V_{o,ref} = %.1f V', p.Vo_ref)}, 'Location', 'southeast', 'FontSize', 7.5);

    ax2 = axes('Parent', parent, 'Units', 'normalized', 'Position', [0.55 0.41 0.41 0.25]);
    plot(ax2, res.t_ms, res.ilo_cyc, 'Color', [0.0 0.50 0.25], 'LineWidth', 1.8); hold(ax2, 'on');
    plot(ax2, res.t_ms, res.io_cyc, 'k--', 'LineWidth', 1.3);
    grid(ax2, 'on'); title(ax2, 'Output Inductor & Load Currents', 'FontSize', 9.5);
    xlabel(ax2, 'Time (ms)', 'FontSize', 8.5); ylabel(ax2, 'Current (A)', 'FontSize', 8.5);
    legend(ax2, {'Inductor i_{Lo}', 'Load i_o'}, 'Location', 'best', 'FontSize', 7.5);

    ax3 = axes('Parent', parent, 'Units', 'normalized', 'Position', [0.07 0.08 0.40 0.25]);
    plot(ax3, res.t_ms, res.ps_cyc, 'Color', [0.90 0.55 0.05], 'LineWidth', 1.6); hold(ax3, 'on');
    plot(ax3, res.t_ms, res.pw_cyc, 'Color', [0.05 0.45 0.80], 'LineWidth', 1.6);
    plot(ax3, res.t_ms, res.pb_cyc, 'Color', [0.65 0.15 0.65], 'LineWidth', 1.6);
    plot(ax3, res.t_ms, res.po_cyc, 'Color', [0.05 0.55 0.20], 'LineWidth', 1.8);
    grid(ax3, 'on'); title(ax3, 'Four-Port Power Flow (P_s + P_w = P_b + P_o + P_{loss})', 'FontSize', 9.5);
    xlabel(ax3, 'Time (ms)', 'FontSize', 8.5); ylabel(ax3, 'Power (W)', 'FontSize', 8.5);
    legend(ax3, {'Solar P_s', 'Wind P_w', 'Battery P_b (+Chg)', 'Output P_o'}, 'Location', 'best', 'FontSize', 7.2);

    ax4 = axes('Parent', parent, 'Units', 'normalized', 'Position', [0.55 0.08 0.41 0.25]);
    plot(ax4, res.t_ms, res.vcs_cyc, 'Color', [0.90 0.55 0.05], 'LineWidth', 1.5); hold(ax4, 'on');
    plot(ax4, res.t_ms, res.vcw_cyc, 'Color', [0.05 0.45 0.80], 'LineWidth', 1.5);
    plot(ax4, res.t_ms, res.vcb_cyc, 'Color', [0.65 0.15 0.65], 'LineWidth', 1.6);
    grid(ax4, 'on'); title(ax4, 'Primary Port Capacitor Voltages (C_S, C_W, C_b)', 'FontSize', 9.5);
    xlabel(ax4, 'Time (ms)', 'FontSize', 8.5); ylabel(ax4, 'Voltage (V)', 'FontSize', 8.5);
    legend(ax4, {'V_{Cs} (Solar)', 'V_{Cw} (Wind)', 'V_{Cb} (Battery)'}, 'Location', 'best', 'FontSize', 7.5);
end

function plotTab2Content(parent, p, res)
    t = res.tz_us;

    ax1 = axes('Parent', parent, 'Units', 'normalized', 'Position', [0.07 0.57 0.41 0.35]);
    stairs(ax1, t, res.g1z + 4.5, 'b-',  'LineWidth', 1.5); hold(ax1, 'on');
    stairs(ax1, t, res.g2z + 3.0, 'r-',  'LineWidth', 1.5);
    stairs(ax1, t, res.g3z + 1.5, 'Color', [0.0 0.55 0.20], 'LineWidth', 1.5);
    stairs(ax1, t, res.g4z + 0.0, 'm-',  'LineWidth', 1.5);
    ylim(ax1, [-0.3 5.9]);
    set(ax1, 'YTick', [0.5 2.0 3.5 5.0], 'YTickLabel', {'S_4 (Free)', 'S_3 (Wind)', 'S_2 (Solar)', 'S_1 (Out)'});
    grid(ax1, 'on'); title(ax1, sprintf('Gate Drive Pulses (f_s = %.0f kHz, 3 Cycles)', p.fs_kHz), 'FontSize', 9.5);
    xlabel(ax1, 'Time (\mus)', 'FontSize', 8.5);

    ax2 = axes('Parent', parent, 'Units', 'normalized', 'Position', [0.55 0.57 0.41 0.35]);
    stairs(ax2, t, res.vpz, 'b-', 'LineWidth', 1.6); hold(ax2, 'on');
    stairs(ax2, t, res.vrz, 'r--', 'LineWidth', 1.5);
    grid(ax2, 'on'); title(ax2, 'Transformer Primary v_{pri} & Rectified v_{rec}', 'FontSize', 9.5);
    xlabel(ax2, 'Time (\mus)', 'FontSize', 8.5); ylabel(ax2, 'Voltage (V)', 'FontSize', 8.5);
    legend(ax2, {'Primary v_{pri}(t)', 'Rectified v_{rec}(t)'}, 'Location', 'best', 'FontSize', 7.5);

    ax3 = axes('Parent', parent, 'Units', 'normalized', 'Position', [0.07 0.10 0.41 0.35]);
    plot(ax3, t, res.ilmz, 'Color', [0.55 0.10 0.65], 'LineWidth', 1.6); hold(ax3, 'on');
    plot(ax3, t, res.ipriz, 'Color', [0.10 0.45 0.75], 'LineWidth', 1.4);
    grid(ax3, 'on');
    title(ax3, sprintf('Magnetizing i_{Lm} & Primary Current i_{pri} (%s)', res.zvsStatus), 'FontSize', 9.5);
    xlabel(ax3, 'Time (\mus)', 'FontSize', 8.5); ylabel(ax3, 'Current (A)', 'FontSize', 8.5);
    legend(ax3, {sprintf('i_{Lm} (Avg=%.2fA)', res.ILm_avg), 'i_{pri}'}, 'Location', 'best', 'FontSize', 7.5);
    text(ax3, 0.03, 0.10, sprintf('ZVS Energy: E_{Llk}=%.2f\\muJ > E_{Coss}=%.2f\\muJ', ...
        res.E_zvs_ind_uJ, res.E_zvs_cap_uJ), 'Units', 'normalized', 'FontSize', 7.8, ...
        'BackgroundColor', [0.93 0.98 0.93], 'EdgeColor', [0.2 0.6 0.2]);

    ax4 = axes('Parent', parent, 'Units', 'normalized', 'Position', [0.55 0.10 0.41 0.35]);
    plot(ax4, t, res.iloz, 'Color', [0.0 0.55 0.25], 'LineWidth', 1.6); hold(ax4, 'on');
    grid(ax4, 'on');
    title(ax4, sprintf('Output Inductor Ripple (\\Delta I_{Lo}=%.3fA, \\Delta V_o=%.1fmV)', res.dILo_A, res.dVo_mV), 'FontSize', 9.5);
    xlabel(ax4, 'Time (\mus)', 'FontSize', 8.5); ylabel(ax4, 'i_{Lo} (A)', 'FontSize', 8.5);
end

function plotTab3Content(parent, p, res, dyn, param)
    % 1. Dynamic 3-Stage Step Disturbance Response
    ax1 = axes('Parent', parent, 'Units', 'normalized', 'Position', [0.07 0.57 0.41 0.35]);
    plot(ax1, dyn.t_ms, dyn.po, 'Color', [0.05 0.55 0.20], 'LineWidth', 1.6); hold(ax1, 'on');
    plot(ax1, dyn.t_ms, dyn.ps, 'Color', [0.90 0.55 0.05], 'LineWidth', 1.4);
    plot(ax1, dyn.t_ms, dyn.pw, 'Color', [0.05 0.45 0.80], 'LineWidth', 1.4);
    plot(ax1, dyn.t_ms, dyn.pb, 'Color', [0.65 0.15 0.65], 'LineWidth', 1.7);
    yl = ylim(ax1);
    plot(ax1, [dyn.t_step1 dyn.t_step1], yl, 'k--', 'LineWidth', 1.0);
    plot(ax1, [dyn.t_step2 dyn.t_step2], yl, 'r--', 'LineWidth', 1.0);
    grid(ax1, 'on');
    title(ax1, 'Dynamic Step: Load Step -> Renewable Drop (Bat Chg/Dischg)', 'FontSize', 9.2);
    xlabel(ax1, 'Time (ms)', 'FontSize', 8.5); ylabel(ax1, 'Power (W)', 'FontSize', 8.5);
    legend(ax1, {'Load P_o', 'Solar P_s', 'Wind P_w', 'Battery P_b (+Chg/-Dis)'}, 'Location', 'best', 'FontSize', 7.2);

    % 2. Closed-loop Vo regulation during steps + Gain Curves
    ax2 = axes('Parent', parent, 'Units', 'normalized', 'Position', [0.55 0.57 0.41 0.35]);
    cols = {'b-', 'r-', 'g-', 'm-'};
    for i = 1:numel(param.n_list)
        plot(ax2, param.d1_vec, param.gain_mat(i,:), cols{i}, 'LineWidth', 1.6); hold(ax2, 'on');
    end
    plot(ax2, res.D1_ss, res.Vo_avg / p.Vb, 'ko', 'MarkerSize', 8, 'MarkerFaceColor', 'y');
    grid(ax2, 'on');
    title(ax2, 'Fig. 37 Steady-State Voltage Gain V_o/V_b = 2nD_1', 'FontSize', 9.5);
    xlabel(ax2, 'Primary Duty Cycle D_1', 'FontSize', 8.5); ylabel(ax2, 'Voltage Gain (V_o / V_b)', 'FontSize', 8.5);
    legend(ax2, {'n = 0.5', 'n = 1.0', 'n = 1.5', 'n = 2.0', 'Operating Pt'}, 'Location', 'northwest', 'FontSize', 7.5);

    % 3. Efficiency vs Output Power & Loss Breakdown
    ax3 = axes('Parent', parent, 'Units', 'normalized', 'Position', [0.07 0.10 0.41 0.35]);
    plot(ax3, param.P_vec, param.eff_vec, 'b-o', 'LineWidth', 1.7, 'MarkerSize', 4); hold(ax3, 'on');
    plot(ax3, res.Po_avg, res.eff_pct, 'rp', 'MarkerSize', 12, 'MarkerFaceColor', 'r');
    grid(ax3, 'on'); ylim(ax3, [max(75, min(param.eff_vec)-3) 100]);
    title(ax3, sprintf('Simulated Efficiency vs Load Power (Peak %.1f%%)', max(param.eff_vec)), 'FontSize', 9.5);
    xlabel(ax3, 'Output Power P_o (W)', 'FontSize', 8.5); ylabel(ax3, 'Efficiency (%)', 'FontSize', 8.5);
    legend(ax3, {'Efficiency Curve', sprintf('Operating Pt (%.1fW, %.1f%%)', res.Po_avg, res.eff_pct)}, 'Location', 'southeast', 'FontSize', 7.5);

    % 4. Battery Power Balance Contour Map
    ax4 = axes('Parent', parent, 'Units', 'normalized', 'Position', [0.55 0.10 0.41 0.35]);
    contourf(ax4, param.ps_grid, param.pw_grid, param.PB_map, 14, 'LineColor', 'none'); hold(ax4, 'on');
    contour(ax4, param.ps_grid, param.pw_grid, param.PB_map, [0 0], 'k--', 'LineWidth', 2.0);
    plot(ax4, res.Ps_avg, res.Pw_avg, 'wo', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
    colorbar(ax4);
    title(ax4, 'Battery Power Map P_b (W) [Dashed: P_b=0 Boundary]', 'FontSize', 9.2);
    xlabel(ax4, 'Solar Power P_s (W)', 'FontSize', 8.5); ylabel(ax4, 'Wind Power P_w (W)', 'FontSize', 8.5);
end

function plotTab4Content(parent, p, res)
    % PDF Table 20: Partially Isolated MPCs + Simulated Fig. 37 [27]
    refs   = {'[34] Int. MPC', '[36] PWM+SRC', '[51] HOMPMLC', '[59] DAB+FB', '[176] FB TPC', '[178] Boost+FB', '[180] PWM+DAB', 'Fig.37 [27] (Sim)'};
    effs   = [95.0, 97.0, 99.5, 94.9, 97.0, 97.0, 94.4, res.eff_pct];
    comps  = [10, 12, 6, 16, 14, 14, 12, 14];
    fs_khz = [50, 176, 50, 50, 100, 60, 50, p.fs_kHz];

    % 1. Efficiency Comparison Bar Chart
    ax1 = axes('Parent', parent, 'Units', 'normalized', 'Position', [0.07 0.57 0.41 0.35]);
    b1 = bar(ax1, 1:7, effs(1:7), 0.60, 'FaceColor', [0.22 0.50 0.78]); hold(ax1, 'on'); %#ok<NASGU>
    bar(ax1, 8, effs(8), 0.60, 'FaceColor', [0.10 0.65 0.30]);
    for k = 1:8
        text(ax1, k, effs(k)+0.6, sprintf('%.1f%%', effs(k)), 'HorizontalAlignment', 'center', 'FontSize', 7.5, 'FontWeight', 'bold');
    end
    ylim(ax1, [85 103]); grid(ax1, 'on');
    set(ax1, 'XTick', 1:8, 'XTickLabel', refs, 'XTickLabelRotation', 25, 'FontSize', 7.8);
    title(ax1, 'PDF Table 20: Partially Isolated MPC Efficiency (%)', 'FontSize', 9.5);
    ylabel(ax1, 'Efficiency (%)', 'FontSize', 8.5);

    % 2. Component Count vs Switching Frequency (Table 20)
    ax2 = axes('Parent', parent, 'Units', 'normalized', 'Position', [0.55 0.57 0.41 0.35]);
    scatter(ax2, fs_khz(1:7), comps(1:7), 85, [0.22 0.50 0.78], 'filled'); hold(ax2, 'on');
    scatter(ax2, fs_khz(8), comps(8), 130, [0.10 0.65 0.30], 'p', 'filled');
    for k = 1:8
        text(ax2, fs_khz(k)+3, comps(k)+0.3, refs{k}, 'FontSize', 7.5);
    end
    xlim(ax2, [30 210]); ylim(ax2, [4 19]); grid(ax2, 'on');
    title(ax2, 'PDF Table 20: Component Count vs Switching Frequency', 'FontSize', 9.5);
    xlabel(ax2, 'Switching Frequency f_s (kHz)', 'FontSize', 8.5); ylabel(ax2, 'Total Components (C,D,S,I)', 'FontSize', 8.5);

    % 3. Power Rating & Scope Comparison (Sections II, III, IV, V, VI)
    ax3 = axes('Parent', parent, 'Units', 'normalized', 'Position', [0.07 0.09 0.41 0.36]);
    catNames = {'Non-Isolated (<1.3 kW)', 'Partially Isolated (<10 kW)', 'Isolated (up to 100 kW)'};
    pMax_kW  = [1.3, 10.0, 100.0];
    pTyp_kW  = [0.25, 1.0, 3.0];
    bar(ax3, [pTyp_kW; pMax_kW]', 'grouped');
    set(ax3, 'YScale', 'log', 'XTick', 1:3, 'XTickLabel', catNames, 'FontSize', 7.8);
    grid(ax3, 'on');
    title(ax3, 'PDF Sec. II & VI: MPC Power Range Comparison (kW, Log)', 'FontSize', 9.2);
    ylabel(ax3, 'Power Rating (kW)', 'FontSize', 8.5);
    legend(ax3, {'Typical Prototype Rating', 'Upper Application Limit'}, 'Location', 'northwest', 'FontSize', 7.5);

    % 4. Complete PDF Table 20 + Fig. 37 Table
    t20 = { ...
        '[34]',  'Integrated MPC',        '--',       10, '50 kHz',  '1:1.25',      '48 V',          '12V, 24V',        'No',  '95%',        '--'; ...
        '[36]',  'Bidir PWM + SRC',       'PWM+PFM',  12, '176 kHz', 'N:1',         '36 V',          '(12-16),(42-45)V','Yes', '(73-97)%',   '150 W'; ...
        '[51]',  'HOMPMLC',               '--',        6, '50 kHz',  '--',          '108 V',         '60 V',            'No',  '99.5%',      '--'; ...
        '[59]',  'DAB + FB',              'PI+PS',    16, '50 kHz',  '2:17, 2:34',  '400V,(40-52)V', '(10-14) V',       'Yes', '94.9%',      '1 kW'; ...
        '[176]', 'FB TPC',                'PWM+PS',   14, '100 kHz', '0.75:1',      '(30-50) V',     '100 V',           'Yes', '97%',        '600 W'; ...
        '[178]', 'Boost + FB',            'PWM+PFM',  14, '60 kHz',  '4:16',        '(25-60) V',     '(300-380) V',     'No',  '97%',        '--'; ...
        '[180]', 'Integrated PWM + DAB',  '--',       12, '50 kHz',  '3:50',        '400 V, 48 V',   '12 V',            'Yes', '(93.5-94.4)%','1 kW'; ...
        'Fig.37 [27]', '4-Port HB (Sim)', 'PI+PWM',   14, sprintf('%.0fkHz',p.fs_kHz), sprintf('1:%.2g:%.2g',p.n,p.n), ...
            sprintf('%.0fV,%.0fV,%.0fV',p.Vs,p.Vw,p.Vb), sprintf('%.2f V',res.Vo_avg), 'Yes', sprintf('%.1f%%',res.eff_pct), sprintf('%.0f W',res.Po_avg)};

    uitable('Parent', parent, 'Units', 'normalized', 'Position', [0.51 0.08 0.47 0.37], ...
        'Data', t20, ...
        'ColumnName', {'Ref', 'Topology', 'Control', 'Comp', 'fs', 'Turns', 'Vin', 'Vo', 'Bidir', 'Eff', 'Rating'}, ...
        'ColumnWidth', {58, 105, 62, 38, 52, 55, 82, 72, 38, 58, 52}, 'FontSize', 7.5);
end

function plotTab5Content(parent, ~, res)
    % 1. PDF Fig. 22 & Table 10: Non-Isolated Power Losses (W)
    ni_names = {'[113] SIMO Eclipse', '[113] SIMO Sunlit', '[44] Bidir Buck', '[44] Bidir Boost', ...
                '[112] SIDO', '[120] TISO Dischg', '[120] TISO No-Bat', '[120] TISO Chg', ...
                '[121] SEPIC DISO', '[112] DISO', '[43] MISO (2kW)'};
    ni_loss  = [0.049, 0.3342, 2.66, 8.54, 8.58, 17.57, 20.83, 25.87, 54.25, 59.28, 138.0];

    ax1 = axes('Parent', parent, 'Units', 'normalized', 'Position', [0.16 0.56 0.33 0.37]);
    barh(ax1, 1:numel(ni_loss), ni_loss, 0.65, 'FaceColor', [0.82 0.32 0.28]);
    for k = 1:numel(ni_loss)
        text(ax1, ni_loss(k)+2, k, sprintf('%.3g W', ni_loss(k)), 'FontSize', 7.5, 'VerticalAlignment', 'middle');
    end
    xlim(ax1, [0 165]); grid(ax1, 'on');
    set(ax1, 'YTick', 1:numel(ni_names), 'YTickLabel', ni_names, 'FontSize', 7.3);
    title(ax1, 'PDF Fig. 22 & Table 10: Non-Isolated Losses (W)', 'FontSize', 9.2);
    xlabel(ax1, 'Total Power Loss (W)', 'FontSize', 8.5);

    % 2. PDF Fig. 34 & Table 18: Isolated Power Losses (W) + Fig. 37
    iso_names = {'[163] 4-Port (100W)', '[159] ICTPC Boost', '[159] ICTPC Buck', ...
                 'Fig. 37 [27] (Sim)', '[163] 4-Port (300W)', '[163] 4-Port (500W)', '[158] 3L-TPC'};
    iso_loss  = [0.535, 2.096, 2.195, res.P_loss, 8.50, 23.40, 74.633];

    ax2 = axes('Parent', parent, 'Units', 'normalized', 'Position', [0.64 0.56 0.33 0.37]);
    barh(ax2, [1 2 3 5 6 7], iso_loss([1 2 3 5 6 7]), 0.65, 'FaceColor', [0.22 0.48 0.78]); hold(ax2, 'on');
    barh(ax2, 4, iso_loss(4), 0.65, 'FaceColor', [0.10 0.65 0.30]);
    for k = 1:numel(iso_loss)
        text(ax2, iso_loss(k)+1.2, k, sprintf('%.3f W', iso_loss(k)), 'FontSize', 7.5, 'VerticalAlignment', 'middle');
    end
    xlim(ax2, [0 92]); grid(ax2, 'on');
    set(ax2, 'YTick', 1:numel(iso_names), 'YTickLabel', iso_names, 'FontSize', 7.5);
    title(ax2, 'PDF Fig. 34 & Table 18: Isolated vs Fig. 37 Loss (W)', 'FontSize', 9.2);
    xlabel(ax2, 'Total Power Loss (W)', 'FontSize', 8.5);

    % 3. Stacked Loss Component Comparison (Tables 10 & 18)
    ax3 = axes('Parent', parent, 'Units', 'normalized', 'Position', [0.07 0.09 0.42 0.35]);
    % Rows: [Conduction, Switching, Diode, Inductor/Xfmr, Cap]
    compMat = [ ...
        60.0,   40.0,   0.0,    38.0,   0.0; ...    % [43] MISO
        46.89,  7.59,   0.693,  19.46,  0.0; ...    % [158] 3L-TPC
        4.34,   47.2,   4.21,   4.82,   3.05; ...   % [112] DISO
        3.78,   1.05,   0.0,    1.97,   1.74; ...   % [44] Boost
        0.0,    14.0,   3.50,   5.90,   0.0; ...    % [163] 500W
        res.P_cond, res.P_sw, res.P_diode, res.P_ind+res.P_xfmr, 0.0]; % Fig 37
    bar(ax3, compMat, 'stacked'); grid(ax3, 'on');
    set(ax3, 'XTick', 1:6, 'XTickLabel', {'[43]MISO', '[158]3L-TPC', '[112]DISO', '[44]Boost', '[163]500W', 'Fig.37'}, 'FontSize', 7.8);
    title(ax3, 'Loss Component Breakdown (PDF Tables 10 & 18)', 'FontSize', 9.2);
    ylabel(ax3, 'Loss (W)', 'FontSize', 8.5);
    legend(ax3, {'Conduction', 'Switching', 'Diode', 'Inductor/Xfmr', 'Capacitor'}, 'Location', 'northeast', 'FontSize', 7.2);

    % 4. Simulated Fig. 37 Detailed Loss Share
    ax4 = axes('Parent', parent, 'Units', 'normalized', 'Position', [0.56 0.09 0.40 0.35]);
    f37_vals = [res.P_cond, res.P_ind, res.P_xfmr, res.P_diode, res.P_sw];
    f37_lbls = {'Conduction+Rb', 'Inductor Lo', 'HFT Core/Winding', 'Diode D3', 'Switching (ZVS)'};
    bar(ax4, f37_vals, 0.55, 'FaceColor', [0.12 0.62 0.35]); grid(ax4, 'on');
    for k = 1:numel(f37_vals)
        text(ax4, k, f37_vals(k)+0.04*max(f37_vals), sprintf('%.3fW', f37_vals(k)), 'HorizontalAlignment', 'center', 'FontSize', 7.8, 'FontWeight', 'bold');
    end
    ylim(ax4, [0 max(0.5, 1.25*max(f37_vals))]);
    set(ax4, 'XTick', 1:5, 'XTickLabel', f37_lbls, 'XTickLabelRotation', 18, 'FontSize', 7.8);
    title(ax4, sprintf('Simulated Fig. 37 Loss Breakdown (Total = %.2f W)', res.P_loss), 'FontSize', 9.2);
    ylabel(ax4, 'Loss (W)', 'FontSize', 8.5);
end

function plotTab6Content(parent)
    % 1. PDF Fig. 1: Global Installed Capacity of Renewable Energy (2013-2023)
    ax1 = axes('Parent', parent, 'Units', 'normalized', 'Position', [0.07 0.57 0.41 0.35]);
    yrs = 2013:2023;
    % Capacity in GW (1 GW = 1000 MW) digitized from PDF Fig. 1 + 2024 text (+550 GW, 20%)
    wind_on = [295 345 410 460 510 555 615 710 795 875 975];
    solar_pv = [138 175 225 295 390 485 590 715 860 1060 1410];
    hydro   = [1135 1175 1210 1245 1275 1300 1320 1345 1365 1390 1420];
    other_re = [152 185 205 220 225 240 265 310 330 305 345];
    bar(ax1, yrs, [wind_on; solar_pv; hydro; other_re]', 'stacked'); grid(ax1, 'on');
    title(ax1, 'PDF Fig. 1: Global Renewable Capacity (2013-2023, +550GW in 2024)', 'FontSize', 8.8);
    xlabel(ax1, 'Year', 'FontSize', 8.5); ylabel(ax1, 'Installed Capacity (GW)', 'FontSize', 8.5);
    legend(ax1, {'On-shore Wind', 'Solar PV', 'Hydropower', 'Bio/CSP/Other'}, 'Location', 'northwest', 'FontSize', 7.2);

    % 2. Non-Isolated MPCs: Efficiency vs Component Count (Tables 4-8)
    ax2 = axes('Parent', parent, 'Units', 'normalized', 'Position', [0.55 0.57 0.41 0.35]);
    % Representative datapoints directly from PDF Tables 4-8
    ni_c = [9 30 10 24 25 12,  10 12 7 8 16 10 13 11 24,  14 8 11,  14 11 16 17,  8 11 17 11];
    ni_e = [94 93.3 94.42 95 96 92.6,  89.5 92.5 94.2 93.62 91 94.3 93.6 95.7 93.5,  94 92.1 98.4,  94.85 86 97 93.5,  97.5 85.04 88 96.5];
    scatter(ax2, ni_c(1:6),   ni_e(1:6),   65, 'b', 'filled'); hold(ax2, 'on');
    scatter(ax2, ni_c(7:15),  ni_e(7:15),  65, 'r', 'filled');
    scatter(ax2, ni_c(16:18), ni_e(16:18), 75, 'g', 'filled');
    scatter(ax2, ni_c(19:22), ni_e(19:22), 75, 'm', 'filled');
    scatter(ax2, ni_c(23:26), ni_e(23:26), 75, 'k', '^', 'filled');
    grid(ax2, 'on'); ylim(ax2, [82 100]);
    title(ax2, 'PDF Tables 4-8: Non-Isolated MPC Efficiency vs Components', 'FontSize', 9.0);
    xlabel(ax2, 'Total Component Count', 'FontSize', 8.5); ylabel(ax2, 'Efficiency (%)', 'FontSize', 8.5);
    legend(ax2, {'SIDO (T4)', 'DISO (T5)', 'DIDO (T6)', 'TISO (T7)', 'MISO (T8)'}, 'Location', 'southeast', 'FontSize', 7.2);

    % 3. Isolated MPCs: Efficiency vs Component Count (Tables 12-16)
    ax3 = axes('Parent', parent, 'Units', 'normalized', 'Position', [0.07 0.09 0.41 0.35]);
    iso_c = [10 21 17 37 13 39,  16 16 15 15 19 16 20,  13 17 25,  14 14 12,  14 34];
    iso_e = [95 94 94 55.97 93.93 90,  95.75 95.35 92.15 92.3 90.85 97.5 95.7,  96 96.4 98.8,  96 92 94.3,  85 88];
    scatter(ax3, iso_c(1:6),   iso_e(1:6),   65, 'b', 'filled'); hold(ax3, 'on');
    scatter(ax3, iso_c(7:13),  iso_e(7:13),  65, 'r', 'filled');
    scatter(ax3, iso_c(14:16), iso_e(14:16), 75, 'g', 'filled');
    scatter(ax3, iso_c(17:19), iso_e(17:19), 75, 'm', 'filled');
    scatter(ax3, iso_c(20:21), iso_e(20:21), 75, 'k', '^', 'filled');
    grid(ax3, 'on'); ylim(ax3, [50 101]);
    title(ax3, 'PDF Tables 12-16: Isolated MPC Efficiency vs Components', 'FontSize', 9.0);
    xlabel(ax3, 'Total Component Count', 'FontSize', 8.5); ylabel(ax3, 'Efficiency (%)', 'FontSize', 8.5);
    legend(ax3, {'SIDO (T12)', 'DISO (T13)', 'DIDO (T14)', 'TISO (T15)', 'SIMO (T16)'}, 'Location', 'southeast', 'FontSize', 7.2);

    % 4. PDF Table 3: Qualitative/Quantitative Score Comparison
    ax4 = axes('Parent', parent, 'Units', 'normalized', 'Position', [0.55 0.09 0.41 0.35]);
    metrics = {'Low Cost', 'Compactness', 'Voltage Gain', 'Power Cap.', 'Isolation', 'Efficiency'};
    % Normalized qualitative scores (1=Low, 2=Medium, 3=High) directly reflecting Table 3
    scores_NI = [3, 3, 1, 1, 0.5, 3]; % Non-Isolated
    scores_PI = [2, 2, 2, 2, 2.0, 3]; % Partially Isolated (Fig. 37)
    scores_IS = [1, 1, 3, 3, 3.0, 2]; % Isolated
    bar(ax4, [scores_NI; scores_PI; scores_IS]', 'grouped'); grid(ax4, 'on');
    ylim(ax4, [0 3.6]);
    set(ax4, 'XTick', 1:6, 'XTickLabel', metrics, 'XTickLabelRotation', 20, 'YTick', [1 2 3], 'YTickLabel', {'Low', 'Medium', 'High'}, 'FontSize', 7.8);
    title(ax4, 'PDF Table 3: Non-Isolated vs Partially Isolated vs Isolated', 'FontSize', 9.0);
    legend(ax4, {'Non-Isolated', 'Partially Isolated (Fig. 37)', 'Isolated'}, 'Location', 'northeast', 'FontSize', 7.2);
end