-- Cases:
-- 1. Start on 0, not (2 options)
-- 2. End on 0, not (2 options)
-- 3. L or R turn (2 options)
-- 4. >100 turn, <100 turn (2 options)

L | R
S0 | S1
E0 | E1
BT | ST

      LS0 LS1 RS0 RS1
E0BT   x   x   x   x   
E0ST   -   x   -   x   
E1BT   x   x   x   x   
E1ST   x   x   x   x   

50
L50  | 0  | +1 | LS1E0ST
L200 | 0  | +2 | LS0E0BT
L50  | 50 |    | LS0E1ST
L150 | 0  | +2 | LS1E0BT
L150 | 50 | +1 | LS0E1BT
L190 | 60 | +2 | LS1E1BT
L10  | 50 |    | LS1E1ST
R50  | 0  | +1 | LS1E0ST
R200 | 0  | +2 | LS0E0BT
R50  | 50 |    | LS0E1ST
R150 | 0  | +2 | LS1E0BT
R150 | 50 | +1 | LS0E1BT
R190 | 40 | +2 | LS1E1BT
R10  | 50 |    | LS1E1ST

Total: 16