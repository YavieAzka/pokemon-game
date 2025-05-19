parent(john, mary).
parent(mary, susan).
parent(john, david).
parent(david, lisa).

grandparent(X, Y) :- parent(X, Z), parent(Z, Y).