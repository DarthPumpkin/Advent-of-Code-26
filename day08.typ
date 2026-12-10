Let $S(1), dots, S(L)$ be the seed sequence of length $L$.
Let $E(k)$ be the $k$-th character of the extended string.
Let $P(k)$ be the $k$-th character of the password.
Let $M$ be the password start and $W$ its length.

We are looking for $P(1) = E(M), dots, P(W) = E(M + W - 1)$.
It seems promising to look for a recursive formula for $E(k)$.
Before any extension, $E(k)$ is defined up to $k=L$.
After $N$ extensions, $E(k)$ is defined up to $k=L + sum_(i=1)^N i = L + ((N+1)N)/2$.

For any given $k$, $E(k)$ is defined iff
$
                            k & <= L + ((N+1)N) / 2 \
                  (k - L) / 2 & <= N(N+1) \
  1/2 ( sqrt(8(k-L) + 1) - 1) & <= N.
  // ceil(sqrt((k-L) / 2)) - 1 &<= N
$
Thus, let $N(k)$ denote the smallest $N$ such that the above inequality holds, i.e.,
$
  N(k) = ceil(1/2 ( sqrt(8(k-L) + 1) - 1)).
$
Defining $ A(N) := L + N(N-1)/2 + 1, $
the slice covering the $N$-th extension in the extended string is $A(N), dots, A(N+1)-1$.
For any given $k$, the offset from the start of the slice is
$
  k - A(N(k)) =: O(k),
$
// so we can always write
// $
//   k = A(N(k)) + O(k).
// $
Now for the recursive formula:
$
  E(k) & = cases(
           E(2N(k) - 1 - O(k)) quad & k > L,
           S(k) quad & k <= L
         )
$
