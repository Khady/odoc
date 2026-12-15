The type checker can remove a module from a signature and keep a type path
into it. Here an `open struct` binds `H`, so `H` is not in the signature of
`M`. The constraint on `M.t` comes from `H.t`, and the row in it keeps the name
`H.a` (https://github.com/ocaml/odoc/issues/1545).

  $ cat m.ml
  module M = struct
    open struct
      module H = struct
        type a = [ `A | `B ]
        type 'x t = int constraint 'x = [< a ]
      end
    end
  
    type 'x t = 'x H.t
  end

  $ ocamlc -c -bin-annot m.ml

odoc cannot resolve `H.a`, so it reads the row without its name and shows its
constructors:

  $ odoc compile m.cmi
  $ odoc link m.odoc
  $ odoc html-generate --indent -o html m.odocl
  $ grep -A6 'id="type-t"' html/M/M/index.html
      <div class="spec type anchored" id="type-t">
       <a href="#type-t" class="anchor"></a>
       <code><span><span class="keyword">type</span> <span>'a t</span></span>
        <span> = int</span>
        <span> <span class="keyword">constraint</span> 
         <span class="type-var">'a</span> = 
         <span>[&lt; `A <span>| `B</span> ]</span>

odoc also reads such a signature from the `.cmt` when it reads the items of an
`include struct`, or the items of an `open struct` that holds another one:

  $ cat nested.ml
  open struct
    open struct
      module H = struct
        type a = [ `A | `B ]
        type 'x t = int constraint 'x = [< a ]
      end
    end
  
    type 'x t = 'x H.t
  end

  $ ocamlc -c -bin-annot incl.ml nested.ml
  $ odoc compile incl.cmt
  $ odoc link incl.odoc
  $ odoc compile nested.cmt
  $ odoc link nested.odoc

A type constructor in a row field can also name `H`. odoc prints such a path
and does not resolve it:

  $ ocamlc -c -bin-annot conj.ml
  $ odoc compile conj.cmi
  $ odoc link conj.odoc
