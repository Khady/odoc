module M = struct
  open struct
    module H = struct
      type a = [ `A | `B of 'r ] as 'r
      type 'x t = int constraint 'x = [< `A | `B of a ]
    end
  end

  type 'x t = 'x H.t
end
