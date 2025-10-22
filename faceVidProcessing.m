function faceVidProcessing(inputPath, project, animal, session)

%crops face videos around whiskerpad and the runs Sweyta's facial motion SVD. Adapted from videoCroppingScript.m and FaceVideoSVD.m

%define preprocessed folder to save data 
outputFolder = fullfile('U:\Cardin Lab\Hannah\PreprocessedData');
dataSavePath = strcat(outputFolder, '\',project, '\',animal, '\',session); 
mkdir(dataSavePath); 

%% Crop Face video 
%find the avi file
if ~exist(fullfile(dataSavePath,'cropped.avi')) 
movName = dir(fullfile(inputPath, animal, session, 'pupil', '*.avi'));
 if isempty(movName) 
    error('face video not found'); 
 end 

 % set up input and output video objects
vIn = VideoReader(fullfile(movName(1).folder,movName(1).name));
vOut = VideoWriter(fullfile(dataSavePath,'cropped.avi'),'Motion JPEG AVI');
vOut.Quality = 100;
vOut.FrameRate = vIn.frameRate;open(vOut); 
happy = false;
while ~happy
figure(123);
happyFrame = read(vIn,sort(randsample(vIn.NumFrames,1)));
%     imshow(happyFrame);
%     title('Select a good frame for cropping')
%     x = input('Are you happy with this frame? (y/n): ','s');
%     if strcmp(x,'y')​
happy = true; end
happy = false;
while ~happy
    figure(123);
    imshow(happyFrame);
    title('Select corners to crop');
    [xs,ys] = ginput(4);
    ys = round(ys);
    xs = round(xs);
    minX = min(xs);
    maxX = max(xs);
    minY = min(ys);
    maxY = max(ys);
    figure(123);
    imshow(happyFrame(minY:maxY,minX:maxX,:));
    title('whiskerCropped')
    x = input('Are you happy with this cropping Hannah? (y/n): ','s');
    if strcmp(x,'y')
        happy = true;
    end
end

vIn = VideoReader(fullfile(movName(1).folder,movName(1).name));
while hasFrame(vIn)
    frame = readFrame(vIn);
    writeVideo(vOut,frame(minY:maxY,minX:maxX,:));
end

close(vOut); 
else 
    display(strcat('face video already cropped for: ', animal, '\', session));
end 
%% Face video SVD 
if ~exist(fullfile(dataSavePath,'absVidR_whiskerCropped.mat'),'file')
resizeRatio =0.3 ; % downsample videos by 1/3
nrDims=200; %number of dimensions for svd;

tmp=dir(fullfile(dataSavePath, '/','cropped.avi'));
%tmp=dir(fullfile(inputPath, '/','*.avi'));
if isempty(tmp),   error(strcat('Missing video for',annimal,'\',session)); end
videoFile=fullfile(tmp.folder,tmp.name);
v = VideoReader(videoFile);
vidHeight=ceil(v.Height*resizeRatio); vidWidth=ceil(v.Width*resizeRatio);
nFrames = v.NumFrames;
disp(strcat('Loading video for',animal,'\',session));
tic
mov=zeros(vidHeight,vidWidth,nFrames,'uint8');
ii=0;
while hasFrame(v)
    ii=ii+1;
    frame=readFrame(v);
    if size(frame,3) == 3
        frame=rgb2gray(frame);
    end
    frame_rz=imresize(frame,resizeRatio);
    mov(:,:,ii)=frame_rz;
end
toc
disp('Done loading video frame');
%         %% do SVD on the raw video
if ~exist(fullfile(dataSavePath,'vidR_whiskerCropped.mat'),'file')
    vidSize=size(mov);
    cVideo = reshape(mov, [], vidSize(3)); %merge all pixels
    %% do fast svd on the whole movie
    mov =  single(cVideo);
    tic
    [~, s, Vr] = fsvd(mov, nrDims, 1, 0);%do fast svd
    vidR = s * Vr'; %multiply S into V, so only U and V from here on
    vidR= bsxfun(@minus, vidR, mean(vidR, 2));
    vidR= bsxfun(@rdivide, vidR, std(vidR, [], 2))'; %this is the video regressor in the model

    disp('First SVD complete'); toc

    save(fullfile(dataSavePath,'vidR_whiskerCropped.mat'),'vidR');
end

%% compute motion energy and repeat svd
if ~exist(fullfile(dataSavePath,'absVidR_whiskerCropped.mat'),'file')
    cVideo = reshape(cVideo, vidSize); %back to original form
    cVideo = cat(3,cVideo(:,:,1),cVideo); %duplicate first frame
    cVideo = abs(diff(cVideo,[],3)); %compute absolute of temporal derivative (motion energy)
    cVideo = reshape(cVideo, [], vidSize(3)); %merge all pixels

    mov =  single(cVideo);
    tic;
    [u, s, Vr] = fsvd(mov, nrDims, 1, 0);
    absVidR = s * Vr'; %multiply S into V, so only U and V from here on
    absVidR = bsxfun(@minus, absVidR, mean(absVidR, 2));
    absVidR = bsxfun(@rdivide, absVidR, std(absVidR, [], 2))'; %this is the motion energy regressor in the model
    disp('Second SVD complete'); toc
    save(fullfile(dataSavePath,'absVidR_whiskerCropped.mat'),'absVidR', 'u','vidHeight', 'vidWidth', 'nrDims');
end
else 
    display(strcat('SVD complete for: ', animal, session))
end 