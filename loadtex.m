function tex = loadtex(mainWindow,folder)
  % Load stimulus images named [color][target][flanker].JPG (e.g., 112.JPG)
  tex = zeros(2,4,4);
  imageFiles = dir(fullfile(folder,'*.JPG'));
  for k = 1:numel(imageFiles)
    [~, imageNumber] = fileparts(imageFiles(k).name);
    if length(imageNumber) == 3 && all(imageNumber >= '1' & imageNumber <= '4')
      digits = imageNumber - '0';
      image = imread(fullfile(folder,imageFiles(k).name));
      tex(digits(1),digits(2),digits(3)) = Screen('MakeTexture',mainWindow,image);
    endif
  endfor
  % check that all images used in the experiment were loaded
  codes = [11 22 33 44 12 21 34 43];          % compatible and incompatible
  for c = 1:2
    for k = 1:numel(codes)
      if tex(c,fix(codes(k)/10),rem(codes(k),10)) == 0
        error('loadtex: missing image %d%d.JPG in %s',c,codes(k),folder);
      endif
    endfor
  endfor
endfunction