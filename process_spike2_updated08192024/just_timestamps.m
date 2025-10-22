function spike2_data = just_timestamps(dataSmrxFile, cedpath, do_vis, vis_isi)
%% extract timestamps from smrx file and align imaging data to spike2 data
    disp('Extracting smrx timestamps');
    spike2_clayton = loadSpike2DataClayton(dataSmrxFile);
    %spike2_clayton = loadSpike2Data(dataSmrxFile, cedpath);

    disp('processing smrx timestamps'); 
    spike2_data = processSpike2Data(spike2_clayton, do_vis, vis_isi);
    %spike2_data.wheelSpeed(spike2_data.wheelSpeed>60)=60;

    if ~isfield(spike2_data, 'pupilFrameOffTimestamps')
        if isfield(spike2_data, 'greenOnTimestamps')
            spike2_data.pupilFrameOnTimestamps = spike2_data.greenOnTimestamps;
            spike2_data.pupilFrameOffTimestamps = spike2_data.greenOffTimestamps;
        elseif isfield(spike2_data, 'blueOnTimestamps')
            spike2_data.pupilFrameOnTimestamps = spike2_data.blueOnTimestamps;
            spike2_data.pupilFrameOffTimestamps = spike2_data.blueOffTimestamps;
        end
    end

    if isfield(spike2_clayton, 'Keyboard')
        spike2_data.keyboard = spike2_clayton.Keyboard;
    end
end