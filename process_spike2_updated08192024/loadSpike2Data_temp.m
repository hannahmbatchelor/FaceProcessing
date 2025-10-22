function spike2Data = loadSpike2Data(dataSmrxFile,varargin)
%%LOADSPIKE2DATA loads spike2 data into a structure with channel names as
%%fields.
% Data is extracted from spike2 files via a dedicated windows specific
% library.
p = inputParser;
addParameter(p,'cedpath','')
parse(p,varargin{:})

if ~isempty(p.Results.cedpath)
    addpath(genpath(p.Results.cedpath))
    CEDS64LoadLib(p.Results.cedpath) % load in the library to read spike2
end

disp(['loading ' dataSmrxFile]);
 if ~exist(convertStringsToChars(dataSmrxFile),'file') % check if file exists
        error('Could not find file');
 else 
    try
        try
            fhand = CEDS64Open(dataSmrxFile); % open if it exists
        catch
            fhand = CEDS64Open(convertStringsToChars(dataSmrxFile));
        end
    catch
        % if library is not already compiled, will end up here.
        error('Could not load smrx file, try passing the ced path as an optional argument')
    end
    if fhand == -1 % check if it opened correctly
        error('Could not open file');
    end
 end

iChanNum = CEDS64MaxChan(fhand); % get number of channels

dsec=CEDS64TimeBase(fhand); % seconds per sample
i64MaxTime  = CEDS64MaxTime( fhand );

spike2Data = struct;
for ichan=1:iChanNum
    %file name, channel num, max num of points, start and end time in ticks
    iType  = CEDS64ChanType( fhand, ichan );
    clear dataBundle;
    switch iType
        %   iType - 0 no channel
%           1 Waveform channel
%           2 Event (falling)
%           3 Event (rising)
%           4 Event (both)
%           5 Marker
%           6 Wavemark
%           7 Realmark
%           8 TextMark
%           9 Realwave
%           or a negative error code
        case 0
            continue
        case 1
            % Waveform channel
            [fRead,fVals,i64Time] = CEDS64ReadWaveF(fhand,ichan,i64MaxTime,0);
            [ ~, sTitleOut ]=CEDS64ChanTitle(fhand,ichan);
            sTitleOut = strrep(sTitleOut,' ','');
            sTitleOut = strrep(sTitleOut,'_','');
            sTitleOut = regexp(sTitleOut,'[A-z]\w+','match');
            dataBundle.data = double(fVals);
            dataBundle.samplingRate = double(fRead/(dsec * i64MaxTime));
            dataBundle.acquisitionOffset = double(i64Time/(dsec * i64MaxTime));
            spike2Data.(sTitleOut{:}) = dataBundle;
        case 2
            % Event (falling) CEDS64ReadEvents
            continue
        case 3
            % Event (rising) CEDS64ReadEvents
            continue
        case 4
            % Event (both)
            [ ~, i64Times, iLevel ] = CEDS64ReadLevels( fhand, ichan, 2^16, 0);
            [ ~, sTitleOut ]=CEDS64ChanTitle(fhand,ichan);
            sTitleOut = strrep(sTitleOut,' ','');
            sTitleOut = strrep(sTitleOut,'_','');
            sTitleOut = regexp(sTitleOut,'[A-z]\w+','match');
            dSeconds  = CEDS64TicksToSecs( fhand, i64Times );
            dataBundle.data = dSeconds;
            dataBundle.intialState = iLevel;
            spike2Data.(sTitleOut{:}) = dataBundle;
        case 5
            % 5 Marker CEDS64ReadMarkers
            [ ~, cMarkers ] = CEDS64ReadMarkers( fhand, ichan, 2^16, 0);
            if ~isempty(cMarkers)
                [ ~, sTitleOut ]=CEDS64ChanTitle(fhand,ichan);
                sTitleOut = strrep(sTitleOut,' ','');
                sTitleOut = strrep(sTitleOut,'_','');
                sTitleOut = regexp(sTitleOut,'[A-z]\w+','match');
                dataBundle.eventTimes = CEDS64TicksToSecs( fhand, [cMarkers.m_Time] );
                dataBundle.data = str2double(string(char(cMarkers(:).m_Code1)));
                spike2Data.(sTitleOut{:}) = dataBundle;
            end
            continue
        case 6
            % Wavemark
            continue
        case 7
            % Realmark
            continue
        case 8
            % TextMark
            continue
        case 9
            % Realwave
            continue 
    end
end

CEDS64Close(fhand);
