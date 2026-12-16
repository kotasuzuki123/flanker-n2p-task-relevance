% Sequence constraints:
% 1. The same target letter is not presented on consecutive trials.
% 2. The same flanker letter is not presented on consecutive trials.
% 3. No more than five consecutive trials have the same compatibility.
% 4. Rare trials are never presented consecutively
%    (incompatible trials in MC; compatible trials in MI).
% 5. The first four trials are of the frequent compatibility type (MC/MI).
% 6. Oddball targets (red) are not presented on consecutive trials or within
%    the first four trials, and the trial following a target is of the
%    frequent compatibility type (MC/MI).
% Stimulus code = color*100 + target*10 + flanker (color: 1 black, 2 red)

function [stim seq flag] = stimselection(stim,seq,condition)
 usestim = stim(randperm(length(stim)));

 if ~isempty(seq)
   preseq = seq(end:-1:1);
   prestimColor = fix(preseq(1)/100);       % 1 = black, 2 = red
   preseq = rem(preseq,100);                % target*10 + flanker
   if length(preseq) > 4
     preseq = preseq(1:5);
   end
   prestimtarget  = fix(preseq(1)/10);
   prestimflanker = rem(preseq(1),10);
   preseqtype = repmat(2,1,length(preseq));
   preseqtype(rem(preseq,10)==fix(preseq/10)) = 1;   % 1 = com, 2 = incom

   % constraints 1 and 2: no repetition of the same target or the same flanker on consecutive trials
   usestim(fix(rem(usestim,100)/10)==prestimtarget | rem(usestim,10)==prestimflanker) = [];
 else
   prestimColor = 1;
   preseqtype = [];
 end

 % compatibility and color of each candidate
 usetype = repmat(2,1,length(usestim));
 usetype(fix(rem(usestim,100)/10) == rem(usestim,10)) = 1;
 isRed = fix(usestim/100) == 2;

 pc = rem(condition,10);          % 1 = MC, 2 = MI, 3/9 = practice (50%)
 remove = false(1,length(usestim));

 % constraint 3: no more than five consecutive trials with the same compatibility
 if sum(preseqtype==1) == 5
   remove = remove | usetype==1;
 elseif sum(preseqtype==2) == 5
   remove = remove | usetype==2;
 end

 if pc == 1 || pc == 2
   rare = 3 - pc;                 % MC: incom (2), MI: com (1)
   % constraint 4: the rare type is not presented on consecutive trials
   if ~isempty(preseqtype) && preseqtype(1) == rare
     remove = remove | usetype==rare;
   end
   % constraints 5 and 6: the first four trials are of the frequent type and are not targets
   if length(seq) < 4
     remove = remove | usetype==rare | isRed;
   end
   % constraint 6: the trial after a target is of the frequent type, and targets are not consecutive
   if prestimColor == 2
     remove = remove | usetype==rare | isRed;
   end
 else
   % practice: only consecutive targets are prohibited
   if prestimColor == 2
     remove = remove | isRed;
   end
 end
 usestim(remove) = [];

 if ~isempty(usestim)
   seq = [seq usestim(1)];
   stim(find(stim==usestim(1),1)) = [];
   flag = 0;
 else
   flag = 1;
 endif
endfunction
