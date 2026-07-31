#-
* pointwise_transformer.frm -- T[f](1) + greedy extraction
*
* sum_{n>=1} f(n)/n^s  =  prod_p NUM(q)/DEN(q),   q = p^{-1}
*
* FUNC is a FORM expression built from primitives:
*   One, Mu, Mu2, Lambda, Dd, TwoOmega, Phi
* composed via:
*   Conv(a,b)    Dirichlet convolution
*   Pow(Phi,n)   pre-cancelled Phi powers (n=-1,-2)
*
* Examples:
*   form pointwise_transformer.frm
*   form -d FUNC=Mu pointwise_transformer.frm
*   form -d 'FUNC=Pow(Phi,-1)' pointwise_transformer.frm
*   form -d 'FUNC=Conv(One,One)' pointwise_transformer.frm

#ifndef `FUNC'
    #define FUNC "One"
#endif
#ifndef `ORDER'
    #define ORDER "12"
#endif

#include- ../src/frm/algexp.hrm
#include- pointwise_bell.hrm
#include- greedy_extract.hrm

Off Statistics;
CFunction Zeta;

* Vehicle expression -- kept alive throughout for $-var assignments.
* FORM executes $x=expr per-term of active expressions; with no terms
* the assignment is skipped.  dummy=1 provides the one term we need.
Local dummy = 1;
$Num = 0;
$Den = 0;
$NumDeg = -1;
$DenDeg = -1;
.sort

* --- Reduce T[FUNC](1) to polynomials in q ---
Local NumExpr = TNum(`FUNC');
Local DenExpr = TDen(`FUNC');
#call ReduceT()
.sort

$Num = NumExpr;
$Den = DenExpr;
.sort

#message === T[`FUNC'](1) ===
#message NUM = `$Num'
#message DEN = `$Den'

* Pole check: HighestPower returns -1 for zero polynomial.
* $NumDeg/$DenDeg pre-initialized to -1 so if HighestPower's
* internal assignments don't fire (zero expr has no terms),
* the default -1 survives and the check catches it.
#call HighestPower($Num,q,$NumDeg)
#call HighestPower($Den,q,$DenDeg)
#if (`$NumDeg' == -1)
    #message T[`FUNC'](1) undefined at s=1 (NUM=0, pole)
    .end
#endif
#if (`$DenDeg' == -1)
    #message T[`FUNC'](1) undefined at s=1 (DEN=0, pole)
    .end
#endif

* --- Extraction setup ---
Drop NumExpr, DenExpr;
$Acc = 1;
.sort

* --- Greedy extraction: factor NUM/DEN into zeta values (greedy_extract.hrm) ---
#call GreedyZetaExtract($Num,$Den,`ORDER',$Acc)

Local Accumulator = `$Acc';
print;
.sort
.end
