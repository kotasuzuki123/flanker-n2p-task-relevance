function stim = makestim(condition, blockIdx)
 % Stimulus code (3 digits) = color*100 + target*10 + flanker
 %   color : 1 = black (non-target), 2 = red (oddball target)
 %   target/flanker : 1-4 (E/F, P/H, N/M, G/J); pairs 1-2 and 3-4
 % condition:
 %   11/12 flanker MC/MI (96)      21/22 oddball MC/MI (96 + 8 targets)
 %   13    flanker short (16)      23    oddball short (16 + 2 targets)
 %   19    flanker long  (48)      29    oddball long  (56 + 8 targets)
 % blockIdx: occurrence of this condition in the session (1-4); used to
 %   balance which stimuli serve as oddball targets across the four blocks

 if nargin < 2, blockIdx = 1; endif
 com   = [111 122 133 144];          % compatible (black)
 incom = [112 121 134 143];          % incompatible (black)
 % stimuli receiving an extra target in each block (each stimulus twice in 4 blocks)
 extra = [1 2; 3 4; 1 3; 2 4];
 ex = extra(mod(blockIdx-1,4)+1,:);

 switch condition
  case {11,21}   % MC: 72 compatible, 24 incompatible
    stim = [repmat(com,1,18) repmat(incom,1,6)];
  case {12,22}   % MI: 24 compatible, 72 incompatible
    stim = [repmat(com,1,6) repmat(incom,1,18)];
  case {13,23}   % short practice: 8 + 8
    stim = [repmat(com,1,2) repmat(incom,1,2)];
  case 19        % flanker long practice: 24 + 24
    stim = [repmat(com,1,6) repmat(incom,1,6)];
  case 29        % oddball long practice: 28 + 28
    stim = [repmat(com,1,7) repmat(incom,1,7)];
 endswitch

 % oddball targets (red = +100)
 switch condition
  case 21   % MC: 6 compatible + 2 incompatible
    targets = [com com(ex) incom(ex)] + 100;
  case 22   % MI: 2 compatible + 6 incompatible
    targets = [com(ex) incom incom(ex)] + 100;
  case 23   % short practice: 1 compatible + 1 incompatible (random)
    targets = [com(randi(4)) incom(randi(4))] + 100;
  case 29   % long practice: one per stimulus
    targets = [com incom] + 100;
  otherwise
    targets = [];
 endswitch
 stim = [stim targets];
endfunction
