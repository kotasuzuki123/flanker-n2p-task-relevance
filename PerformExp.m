function PerformExp(conditionnum,com)
  % conditionnum: 1-8 = main session (counterbalancing order)
  %               11-18 = long practice for order 1-8 (10 + order)
 
  order      = rem(conditionnum,10);            % 1-8
  isPractice = conditionnum > 10;

  % response setting
  KbName('UnifyKeyNames');
  % flanker task: target letters 1-4 (E/F, P/H, N/M, G/J) -> D, K, S, L
  respKeys = [KbName('d') KbName('k') KbName('s') KbName('l')];
  % oddball task: B key
  oddKey = KbName('b');

  % keyboard
  keyList = zeros(1,256);
  keyList([respKeys oddKey]) = 1;
  [idx,names] = GetKeyboardIndices;
  % select the main USB keyboard (excluding auxiliary devices such as "Consumer Control" and "System Control")
  match = cellfun(@(x) ~isempty(strfind(x,'USB')) && ...
                       isempty(regexpi(x,'control|consumer|system|mouse','once')), names);
  if any(match)
    keyboardindex = idx(find(match,1));
  else
    keyboardindex = idx(1);
  endif
  KbQueueCreate(keyboardindex,keyList);
  KbQueueStart(keyboardindex);

  % letter sets: 1 = EPNG, 2 = FHMJ
  flankerSet = 1 + (order > 4);                 % orders 1-4 -> EPNG, 5-8 -> FHMJ
  oddballSet = 3 - flankerSet;

  %condition
  flanker1=[11 12 12 11];
  flanker2=[12 11 11 12];
  oddball1=[21 22 22 21];
  oddball2=[22 21 21 22];

  if isPractice
    if any(order == [1 3 5 7])                  % flanker first
      conditions=[29 19 19];                    % oddball practice -> flanker practice x2
    else                                        % oddball first
      conditions=[19 19 29];                    % flanker practice x2 -> oddball practice
    endif
  else
    switch order
     case {1,5}   % flanker first, starting with MC
      conditions=[flanker1 23 oddball2 oddball1 13 flanker2];
     case {2,6}   % oddball first, starting with MC
      conditions=[oddball1 13 flanker2 flanker1 23 oddball2];
     case {3,7}   % flanker first, starting with MI
      conditions=[flanker2 23 oddball1 oddball2 13 flanker1];
     case {4,8}   % oddball first, starting with MI
      conditions=[oddball2 13 flanker1 flanker2 23 oddball1];
    endswitch
  endif

  try
    %stimulus reading
    grey = [100 100 100];
    [mainWindow, wRect] = Screen('OpenWindow',0,grey);
    HideCursor;
    back=Screen('MakeTexture',mainWindow,uint8(repmat(reshape(grey,1,1,3),[378 1134 1])));
    Priority(MaxPriority(mainWindow));

    % start screens (instructions differ between letter sets)
    startF=Screen('MakeTexture',mainWindow,imread(fullfile('image',num2str(flankerSet),'start1.JPG')));
    startO=Screen('MakeTexture',mainWindow,imread(fullfile('image',num2str(oddballSet),'start2.JPG')));

    % stimulus textures: tex(color,target,flanker)
    texF = loadtex(mainWindow,fullfile('image',num2str(flankerSet)));
    texO = loadtex(mainWindow,fullfile('image',num2str(oddballSet)));

    for count = 1:length(conditions)
     if(count<10)
      filename=["0",num2str(count)];
     else
      filename=num2str(count);
     endif
      blockIdx = sum(conditions(1:count) == conditions(count));
      stim = randseq(conditions(count),blockIdx);
      % SOA: 1.7 s and 1.8 s equally often (all trial numbers are even)
      SOA = [repmat(1.7,1,length(stim)/2) repmat(1.8,1,length(stim)/2)];
      SOA = SOA(randperm(length(SOA)));
      if fix(conditions(count)/10) == 1         % flanker task (10-19)
        tex = texF;  startTex = startF;
      else                                      % oddball task (20-29)
        tex = texO;  startTex = startO;
      endif
      Exp(mainWindow,tex,com,back,startTex,respKeys,oddKey,keyboardindex,filename,stim,SOA,conditions(count),num2str(count));
    endfor
  catch e
    KbQueueStop(keyboardindex);
    KbQueueRelease(keyboardindex);
    ShowCursor;
    Screen('CloseAll');
    Priority(0);
    rethrow(e);
  end_try_catch
  KbQueueStop(keyboardindex);
  KbQueueRelease(keyboardindex);
  ShowCursor;
  Screen('CloseAll');
  Priority(0);
endfunction