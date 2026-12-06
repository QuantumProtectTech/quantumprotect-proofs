-- Lab/Spec.lean — только ядро Lean 4, без Mathlib
namespace Lab

def chain {α : Type} (H : α → α) : Nat → α → α
  | 0, x => x
  | n + 1, x => H (chain H n x)

/-! Lamport: сообщение = List Bool -/
structure LamportKey (α : Type) where
  zero : List α
  one  : List α

def LamportKey.pub {α : Type} (H : α → α) (sk : LamportKey α) : LamportKey α :=
  ⟨sk.zero.map H, sk.one.map H⟩

def lamportSign {α : Type} (sk : LamportKey α) (m : List Bool) : List α :=
  (m.zip (sk.zero.zip sk.one)).map fun (b, x0, x1) => if b then x1 else x0

def lamportVerify {α : Type} [DecidableEq α] (H : α → α) (pk : LamportKey α)
    (m : List Bool) (sig : List α) : Bool :=
  sig.length == m.length && pk.zero.length == m.length && pk.one.length == m.length &&
  ((m.zip sig).zip (pk.zero.zip pk.one)).all fun ((b, s), (p0, p1)) =>
    decide (H s = if b then p1 else p0)

/-! Дерево Меркла: листья заданы функцией Nat → α -/
def merkleRoot {α : Type} (N : α → α → α) : Nat → (Nat → α) → α
  | 0, leaf => leaf 0
  | h + 1, leaf => N (merkleRoot N h leaf) (merkleRoot N h fun j => leaf (2 ^ h + j))

def authPath {α : Type} (N : α → α → α) : Nat → (Nat → α) → Nat → List α
  | 0, _, _ => []
  | h + 1, leaf, i =>
    if i < 2 ^ h then authPath N h leaf i ++ [merkleRoot N h fun j => leaf (2 ^ h + j)]
    else authPath N h (fun j => leaf (2 ^ h + j)) (i - 2 ^ h) ++ [merkleRoot N h leaf]

def climb {α : Type} (N : α → α → α) : α → Nat → List α → α
  | x, _, [] => x
  | x, i, s :: rest => climb N (if i % 2 = 0 then N x s else N s x) (i / 2) rest

/-! W-OTS: цифры сообщения в базе w + контрольная сумма -/
def checksum (w : Nat) (d : List Nat) : Nat := d.foldl (fun acc x => acc + (w - 1 - x)) 0

def toBaseW (w : Nat) : Nat → Nat → List Nat          -- старшая цифра первой
  | 0, _ => []
  | k + 1, n => toBaseW w k (n / w) ++ [n % w]

def fromBaseW (w : Nat) (ds : List Nat) : Nat := ds.foldl (fun acc x => acc * w + x) 0

def wotsDigits (w len2 : Nat) (d : List Nat) : List Nat := d ++ toBaseW w len2 (checksum w d)

def wotsPub {α : Type} (H : α → α) (w : Nat) (sk : List α) : List α := sk.map (chain H (w - 1))

def wotsSign {α : Type} (H : α → α) (w len2 : Nat) (sk : List α) (d : List Nat) : List α :=
  ((wotsDigits w len2 d).zip sk).map fun (a, s) => chain H a s

def wotsRecover {α : Type} (H : α → α) (w len2 : Nat) (d : List Nat) (sig : List α) : List α :=
  ((wotsDigits w len2 d).zip sig).map fun (a, s) => chain H (w - 1 - a) s

def wotsVerify {α : Type} [DecidableEq α] (H : α → α) (w len2 : Nat)
    (pk : List α) (d : List Nat) (sig : List α) : Bool :=
  sig.length == pk.length && (wotsDigits w len2 d).length == pk.length &&
  decide (wotsRecover H w len2 d sig = pk)

/-! XMSS-подобная схема -/
structure XmssParams (α : Type) where
  H : α → α
  N : α → α → α
  L : List α → α
  w : Nat
  len2 : Nat
  h : Nat

structure XmssSig (α : Type) where
  idx  : Nat
  wots : List α
  path : List α

def XmssParams.leaves {α : Type} (P : XmssParams α) (sk : Nat → List α) : Nat → α :=
  fun i => P.L (wotsPub P.H P.w (sk i))

def XmssParams.root {α : Type} (P : XmssParams α) (sk : Nat → List α) : α :=
  merkleRoot P.N P.h (P.leaves sk)

/-- st = следующий свободный лист; none = ключ исчерпан -/
def XmssParams.sign {α : Type} (P : XmssParams α) (sk : Nat → List α) (st : Nat)
    (d : List Nat) : Option (Nat × XmssSig α) :=
  if st < 2 ^ P.h then
    some (st + 1, ⟨st, wotsSign P.H P.w P.len2 (sk st) d, authPath P.N P.h (P.leaves sk) st⟩)
  else none

def XmssParams.verify {α : Type} [DecidableEq α] (P : XmssParams α) (root : α)
    (d : List Nat) (sig : XmssSig α) : Bool :=
  decide (sig.idx < 2 ^ P.h) && sig.path.length == P.h &&
  decide (climb P.N (P.L (wotsRecover P.H P.w P.len2 d sig.wots)) sig.idx sig.path = root)

def XmssParams.run {α : Type} (P : XmssParams α) (sk : Nat → List α) :
    Nat → List (List Nat) → List (List Nat × XmssSig α)
  | _, [] => []
  | st, d :: ds =>
    match P.sign sk st d with
    | some (st', sig) => (d, sig) :: XmssParams.run P sk st' ds
    | none => []

end Lab
