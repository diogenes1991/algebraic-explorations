#-
#include ../src/frm/algexp.hrm
#include greedy_extract.hrm

Off Statistics;

Symbol q;
CFunction Zeta;

* We work with lots of dollar variables,
* so we need to have a (dummy) active expression
Local dummy = 1;

* Numerator and denominator of for
* the sample function 1 / (n*phi(n))
* (where phi is the Euler totient function)
$Num = 1 - q + q^3;
$Den = 1 - q - q^2 + q^3;
$Acc = 1;
.sort

#call GreedyZetaExtract($Num,$Den,20,$Acc)

Local Accumulator = `$Acc';
print;

.sort
.end
