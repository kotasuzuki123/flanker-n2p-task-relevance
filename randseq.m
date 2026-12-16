function seq = randseq(condition,blockIdx)
 % condition: 11/12/13/19 (flanker), 21/22/23/29 (oddball)
 % blockIdx : occurrence of this condition in the session (1-4)
 flag = 1;
 while flag == 1
   stim = makestim(condition,blockIdx);
   seqnum = length(stim);
   seq = [];
   flag = 0;
   while length(seq) < seqnum
     [stim seq flag] = stimselection(stim,seq,condition);
     if flag == 1
       break
     endif
   endwhile
 endwhile
endfunction
