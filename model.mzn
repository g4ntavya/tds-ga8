% Meridian Logistics night-shift assignment -- instance FG-C68F71E7AC
% Solver: MiniZinc (constraint programming). Reconciled per brief (Section G governs,
% Section F waived so J18 keeps M6; Section E2 => M1 runs EXACTLY 3; Section E is guidance only).
% Jobs J1..J18 assigned to packing lines M1..M6 (tier = line index 1..6) at minimum cost.
include "globals.mzn";

int: nJ = 18;            % jobs J1..J18
int: nM = 6;             % lines M1..M6
set of int: JOBS = 1..nJ;
set of int: LINES = 1..nM;

% running cost[job, line]
array[JOBS,LINES] of int: cost = array2d(JOBS,LINES, [
  1,11,12,13,10,11,   % J1
  13,3,12,7,9,12,     % J2
  9,7,2,10,8,7,       % J3
  13,12,11,2,7,1,     % J4
  9,8,8,11,1,8,       % J5
  9,9,8,3,12,7,       % J6
  2,8,8,7,13,10,      % J7
  7,1,8,13,9,9,       % J8
  3,13,7,11,10,11,    % J9
  10,12,10,7,7,1,     % J10
  8,3,12,11,13,8,     % J11
  8,9,10,12,3,12,     % J12
  7,7,8,13,7,1,       % J13
  13,10,1,9,10,10,    % J14
  8,12,12,9,13,1,     % J15
  10,12,3,10,12,7,    % J16
  13,12,13,2,7,9,     % J17
  12,7,10,7,9,1 ]);   % J18

% reconciled eligibility (brief Section B, with J18 restored to M6 by Section G)
array[JOBS] of set of int: elig = [
  {1,2,3,5}, {2,3,4}, {1,2,3,4}, {4,6}, {4,5}, {4,5,6}, {1,3,4,6}, {2,3},
  {1,2,4,5}, {1,3,5,6}, {2,3,4}, {2,5}, {2,3,4,6}, {1,3,4,5}, {1,3,5,6},
  {1,3,4,5}, {1,4,5,6}, {1,3,4,6} ];

array[JOBS] of var LINES: x;   % x[j] = line of job j

constraint forall(j in JOBS)( x[j] in elig[j] );

% Section A: each line <= 4 jobs ; Section E2: M1 exactly 3
constraint forall(m in LINES)( sum(j in JOBS)(x[j]=m) <= 4 );
constraint sum(j in JOBS)(x[j]=1) = 3;

% Section C separations (never same line)
constraint x[15] != x[6];
constraint x[18] != x[2];
constraint x[6]  != x[8];
constraint x[1]  != x[5];
constraint x[10] != x[5];

% Section D tier precedence (strictly lower line index = higher priority)
constraint x[7]  < x[17];
constraint x[17] < x[13];
constraint x[11] < x[18];
constraint x[6]  < x[10];

var int: total = sum(j in JOBS)( cost[j, x[j]] );
constraint total <= 34;
solve minimize total;

output ["instance=FG-C68F71E7AC\n"] ++
       ["total=" ++ show(total) ++ "\n"] ++
       [ "J" ++ show(j) ++ "=M" ++ show(fix(x[j])) ++ "\n" | j in JOBS ];
