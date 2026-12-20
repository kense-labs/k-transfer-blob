---- MODULE Contract ----
\* sync: a4ba8812c3c44f4a7d7845e7a9faa29e77361cb6
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@a4ba881
\* anchor accepted: verification/model.k:5@a4ba881
\* anchor post: verification/model.k:5@a4ba881
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,3,5,6,7}
Observed == {1,2,3,5,6,7}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@a4ba881
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
