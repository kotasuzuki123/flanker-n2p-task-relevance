function Exp(mainWindow,tex,com,back,startTex,respKeys,oddKey,keyboardindex,filename,stim,SOA,condition,count)
  OffsetTime=100/1000;
  res=zeros(length(stim),7);
  triggerOffsetTime=0.05;
  black=[0 0 0];

  ifi = Screen('GetFlipInterval', mainWindow);
  offsetFrames = round(OffsetTime/ifi);
  
  Screen('TextSize',mainWindow,72);
  Screen('DrawTexture',mainWindow,startTex);
  DrawFormattedText(mainWindow,count,100,100,black);
  Screen('Flip',mainWindow);
  

  KbQueueFlush(keyboardindex);   % discard key presses made before the start screen
  if fix(condition/10) == 1      % flanker task: press all four response keys
    startKeys = respKeys;
  else                           % oddball task: press the B key
    startKeys = oddKey;
  endif
  done = false(1,length(startKeys));
  while ~all(done)
    [pressed, firstPress] = KbQueueCheck(keyboardindex);
    if pressed
      done = done | (firstPress(startKeys) > 0);
    end
    WaitSecs('YieldSecs',0.001);
  end
  KbQueueFlush(keyboardindex);
  
  Screen('DrawTexture',mainWindow,back);
  Screen('Flip',mainWindow);
  WaitSecs(1.5);
  Screen('DrawTexture',mainWindow,back);
  vbl=Screen('Flip',mainWindow);
  nextFlip = vbl + 0.5*ifi;
  for i=1:length(stim)   
   KbQueueFlush(keyboardindex);
   resp=0;
   respTime=NaN;
   
   color = fix(stim(i)/100);
   target = fix(rem(stim(i),100)/10);
   flanker = rem(stim(i),10);

   % stimulus
   Screen('DrawTexture', mainWindow, tex(color,target,flanker));
   stimOnset = Screen('Flip', mainWindow, nextFlip);

   % trigger
   IOPort('ConfigureSerialPort',com,'DTR=0');
   WaitSecs('UntilTime', stimOnset + triggerOffsetTime);
   IOPort('ConfigureSerialPort',com,'DTR=1');

   % stimulus offset
   Screen('DrawTexture',mainWindow,back);
   vbl = Screen('Flip', mainWindow, stimOnset + (offsetFrames-0.5)*ifi);
   
   % SOA wait: next stimulus onset = stimOnset + SOA (no extra frame)
   soaFrames = round(SOA(i)/ifi);
   nextFlip = stimOnset + (soaFrames-0.5)*ifi;
   WaitSecs('UntilTime', nextFlip - ifi);

   [pressed, firstPress] = KbQueueCheck(keyboardindex);
   firstPress(firstPress < stimOnset) = 0;      % ignore key presses made before stimulus onset
   pressTimes = firstPress(firstPress > 0);
   if ~isempty(pressTimes)
     [respTime, ~] = min(pressTimes);
     keyIndex = find(firstPress == respTime, 1);
     if any(keyIndex == respKeys)
       resp = find(keyIndex == respKeys);   % 1-4: the letter assigned to the pressed key
     elseif keyIndex == oddKey
       resp = 5;                            % oddball response
     endif
   endif
  
  if(resp==0)
    rt=NaN;
   else
    rt=(respTime-stimOnset)*1000;
   end
   res(i,1)=stim(i);
   res(i,2)=resp;
   res(i,3)=rt;
   res(i,4)=condition;
   res(i,5)=i;
   res(i,6)=SOA(i);
   res(i,7)=fix(rem(stim(i),100)/10);
 endfor
 dlmwrite([filename '_' num2str(condition) '_272.txt'],res);
endfunction