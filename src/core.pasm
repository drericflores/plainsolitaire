; =====================================================================
;  Plain Solitaire  -  game state and rules: Klondike, FreeCell, Spider
;  A card is suit * 16 + rank   (suit 0 spades, 1 hearts, 2 diamonds, 3 clubs; rank 0 = ace .. 12 = king)
;
;  Piles by game:
;    Klondike  0 stock, 1 waste, 2..5 foundations (one per suit), 6..12 columns
;    FreeCell  0..3 free cells, 4..7 foundations (one per suit), 8..15 columns
;    Spider    0 stock, 1..8 finished runs, 9..18 columns
;  All game numbers live in one block of 8-byte slots so that one copy makes an undo snapshot.
; =====================================================================

use functions rand, srand, memcpy, memmove, time

constant k_shift is 7
constant k_n is 2560
constant k_down is 2580
constant k_score is 2600
constant k_moves is 2601
constant k_slots is 2602
constant k_size is 20816
constant k_undo_tail is 2060784
constant k_none is 999
constant k_undo_max is 100
constant kd_stock is 0
constant kd_waste is 1
constant kd_found is 2
constant kd_tab is 3
constant kd_cell is 4
constant kd_done is 5

space gm is 20816 bytes
space undo_buf is 2081600 bytes
space deck is 832 bytes
number undo_top is 0
number g_game is 0
number g_tab0 is 6
number g_ntab is 7
number g_piles is 13
number g_found0 is 2
number g_tw is 1000
number g_th is 870
number g_dyd is 14
number g_dyu is 30
number g_draw is 1
number g_sel_p is 999
number g_sel_i is 0
number g_won is 0
number g_seed is 1
number g_secs is 0
number g_hit_i is 0
; cosmetic flight of one card (the move itself is already done): see draw.pasm
number fly_on is 0
number fly_card is 0
number fly_x is 0
number fly_y is 0
number fly_dp is 0
number fly_t is 0
; a finished Spider run waiting to be animated
number g_fin_p is 999
number g_fin_from is 0
number g_fin_i is 0
number g_fin_d is 0
number g_fin_card is 0
; automatic finish (cards fly up to the foundations)
number g_auto is 0

; 0 Klondike, 1 FreeCell, 2 Spider: how the table is laid out and which piles exist
begin function set_game takes game
    copy game into g_game
    if game is equal-to 0
        copy 6 into g_tab0
        copy 7 into g_ntab
        copy 13 into g_piles
        copy 2 into g_found0
        copy 1000 into g_tw
        copy 870 into g_th
        copy 14 into g_dyd
        copy 30 into g_dyu
    end if
    if game is equal-to 1
        copy 8 into g_tab0
        copy 8 into g_ntab
        copy 16 into g_piles
        copy 4 into g_found0
        copy 1105 into g_tw
        copy 940 into g_th
        copy 30 into g_dyd
        copy 30 into g_dyu
    end if
    if game is equal-to 2
        copy 9 into g_tab0
        copy 10 into g_ntab
        copy 19 into g_piles
        copy 99 into g_found0
        copy 1266 into g_tw
        copy 920 into g_th
        copy 12 into g_dyd
        copy 28 into g_dyu
    end if
finish function

begin function pile_kind takes p
    if g_game is equal-to 0
        if p is equal-to 0
            copy kd_stock into result
            finish function
        end if
        if p is equal-to 1
            copy kd_waste into result
            finish function
        end if
        if p is less-than 6
            copy kd_found into result
            finish function
        end if
        copy kd_tab into result
        finish function
    end if
    if g_game is equal-to 1
        if p is less-than 4
            copy kd_cell into result
            finish function
        end if
        if p is less-than 8
            copy kd_found into result
            finish function
        end if
        copy kd_tab into result
        finish function
    end if
    if p is equal-to 0
        copy kd_stock into result
        finish function
    end if
    if p is less-than 9
        copy kd_done into result
        finish function
    end if
    copy kd_tab into result
finish function

begin function gget takes i
    copy gm into scratch-1
    copy 8 bytes at scratch-1 plus i times 8 into result
finish function

begin function gput takes i, v
    copy gm into scratch-1
    copy v into 8 bytes at scratch-1 plus i times 8
finish function

begin function cget takes p, i
    shift p left by k_shift
    add i to p
    call gget with p
finish function

begin function cput takes p, i, v
    shift p left by k_shift
    add i to p
    call gput with p, v
finish function

begin function ncount takes p
    add k_n to p
    call gget with p
finish function

begin function nput takes p, v
    add k_n to p
    call gput with p, v
finish function

begin function dcount takes p
    add k_down to p
    call gget with p
finish function

begin function dput takes p, v
    add k_down to p
    call gput with p, v
finish function

begin function rank_of takes c
    copy c into result
    bit-and result with 15
finish function

begin function suit_of takes c
    copy c into result
    shift result right by 4
finish function

begin function is_red takes c
    call suit_of with c
    if result is equal-to 1
        copy 1 into result
        finish function
    end if
    if result is equal-to 2
        copy 1 into result
        finish function
    end if
    copy 0 into result
finish function

begin function score_add takes amount
    call gget with k_score
    add amount to result
    if result is less-than 0
        copy 0 into result
    end if
    call gput with k_score, result
finish function

begin function is_found takes p
    copy p into result
    subtract g_found0 from result
    if result is less-than 0
        copy 0 into result
        finish function
    end if
    if result is greater-than 3
        copy 0 into result
        finish function
    end if
    copy 1 into result
finish function

; ---------------------------------------------------------------- undo
begin function push_undo keeping keep-1 as slot, keep-2 as addr
    copy undo_top into slot
    if slot is at-least k_undo_max
        copy undo_buf into addr
        add k_size to addr
        call memmove with undo_buf, addr, k_undo_tail
        copy 99 into slot
    end if
    copy slot into addr
    multiply addr by k_size
    copy undo_buf into scratch-1
    add scratch-1 to addr
    call memcpy with addr, gm, k_size
    add 1 to slot
    copy slot into undo_top
    copy 0 into result
finish function

begin function do_undo keeping keep-1 as slot, keep-2 as addr
    copy undo_top into slot
    if slot is equal-to 0
        copy 0 into result
        finish function
    end if
    subtract 1 from slot
    copy slot into undo_top
    copy slot into addr
    multiply addr by k_size
    copy undo_buf into scratch-1
    add scratch-1 to addr
    call memcpy with gm, addr, k_size
    copy 0 into fly_on
    copy 0 into g_auto
    copy 999 into g_fin_p
    copy k_none into g_sel_p
    copy 1 into result
finish function

; ---------------------------------------------------------------- runs of cards
; the cards from idx up to the top of pile src go down in rank, each a different colour from the one before
begin function run_alt_ok takes src, idx keeping keep-3 as n with locals a, b
    call ncount with src
    copy result into n
    subtract 1 from n
    repeat while idx is less-than n
        call cget with src, idx
        copy result into a
        copy idx into scratch-1
        add 1 to scratch-1
        call cget with src, scratch-1
        copy result into b
        call is_red with a
        copy result into scratch-2
        call is_red with b
        if result is equal-to scratch-2
            copy 0 into result
            finish function
        end if
        call rank_of with a
        copy result into scratch-2
        call rank_of with b
        add 1 to result
        if result is not-equal-to scratch-2
            copy 0 into result
            finish function
        end if
        add 1 to idx
    end repeat
    copy 1 into result
finish function

; the cards from idx up to the top go down in rank, all of one suit
begin function run_suit_ok takes src, idx keeping keep-3 as n with locals a, b
    call ncount with src
    copy result into n
    subtract 1 from n
    repeat while idx is less-than n
        call cget with src, idx
        copy result into a
        copy idx into scratch-1
        add 1 to scratch-1
        call cget with src, scratch-1
        copy result into b
        call suit_of with a
        copy result into scratch-2
        call suit_of with b
        if result is not-equal-to scratch-2
            copy 0 into result
            finish function
        end if
        call rank_of with a
        copy result into scratch-2
        call rank_of with b
        add 1 to result
        if result is not-equal-to scratch-2
            copy 0 into result
            finish function
        end if
        add 1 to idx
    end repeat
    copy 1 into result
finish function

; ---------------------------------------------------------------- the rules
begin function can_found takes c, dest with locals n
    call suit_of with c
    add g_found0 to result
    if result is not-equal-to dest
        copy 0 into result
        finish function
    end if
    call ncount with dest
    copy result into n
    call rank_of with c
    if result is not-equal-to n
        copy 0 into result
        finish function
    end if
    copy 1 into result
finish function

begin function can_tab takes c, dest with locals n, top
    call ncount with dest
    copy result into n
    if n is equal-to 0
        if g_game is not-equal-to 0
            copy 1 into result
            finish function
        end if
        call rank_of with c
        if result is equal-to 12
            copy 1 into result
            finish function
        end if
        copy 0 into result
        finish function
    end if
    subtract 1 from n
    call cget with dest, n
    copy result into top
    if g_game is equal-to 2
        call rank_of with top
        copy result into n
        call rank_of with c
        add 1 to result
        if result is equal-to n
            copy 1 into result
        otherwise
            copy 0 into result
        end if
        finish function
    end if
    call is_red with top
    copy result into n
    call is_red with c
    if result is equal-to n
        copy 0 into result
        finish function
    end if
    call rank_of with top
    copy result into n
    call rank_of with c
    add 1 to result
    if result is not-equal-to n
        copy 0 into result
        finish function
    end if
    copy 1 into result
finish function

; FreeCell: the most cards that may move at once to dest = (empty cells + 1) * 2 ^ (empty columns, not counting dest)
begin function max_run takes dest keeping keep-2 as cells, keep-3 as cols, keep-4 as p
    copy 0 into cells
    copy 0 into p
    repeat while p is less-than 4
        call ncount with p
        if result is equal-to 0
            add 1 to cells
        end if
        add 1 to p
    end repeat
    copy 0 into cols
    copy g_tab0 into p
    repeat while p is less-than g_piles
        if p is not-equal-to dest
            call ncount with p
            if result is equal-to 0
                add 1 to cols
            end if
        end if
        add 1 to p
    end repeat
    copy cells into result
    add 1 to result
    repeat while cols is greater-than 0
        multiply result by 2
        subtract 1 from cols
    end repeat
finish function

; turn up the new top card of a column
begin function flip_check takes p with locals n, d
    if p is less-than g_tab0
        copy 0 into result
        finish function
    end if
    call ncount with p
    copy result into n
    if n is equal-to 0
        copy 0 into result
        finish function
    end if
    call dcount with p
    copy result into d
    if d is at-least n
        subtract 1 from n
        call dput with p, n
        if g_game is equal-to 0
            call score_add with 5
        end if
    end if
    copy 0 into result
finish function

; can the cards from idx up in pile src be picked up at all?
begin function can_pick takes src, idx with locals n, kind
    call pile_kind with src
    copy result into kind
    call ncount with src
    copy result into n
    if idx is at-least n
        copy 0 into result
        finish function
    end if
    if kind is equal-to kd_tab
        call dcount with src
        if idx is less-than result
            copy 0 into result
            finish function
        end if
        if g_game is equal-to 0
            copy 1 into result
            finish function
        end if
        if g_game is equal-to 1
            call run_alt_ok with src, idx
            finish function
        end if
        call run_suit_ok with src, idx
        finish function
    end if
    subtract 1 from n
    if idx is not-equal-to n
        copy 0 into result
        finish function
    end if
    if kind is equal-to kd_waste
        copy 1 into result
        finish function
    end if
    if kind is equal-to kd_cell
        copy 1 into result
        finish function
    end if
    if kind is equal-to kd_found
        if g_game is equal-to 0
            copy 1 into result
            finish function
        end if
    end if
    copy 0 into result
finish function

; Spider: thirteen cards of one suit, king down to ace, on top of a column are taken off the table
begin function spider_check takes p keeping keep-2 as n, keep-3 as start with locals q, j
    call ncount with p
    copy result into n
    if n is less-than 13
        copy 0 into result
        finish function
    end if
    copy n into start
    subtract 13 from start
    call dcount with p
    if start is less-than result
        copy 0 into result
        finish function
    end if
    call cget with p, start
    call rank_of with result
    if result is not-equal-to 12
        copy 0 into result
        finish function
    end if
    call run_suit_ok with p, start
    if result is equal-to 0
        copy 0 into result
        finish function
    end if
    copy 1 into q
    repeat while q is less-than 9
        call ncount with q
        if result is equal-to 0
            stop repeating
        end if
        add 1 to q
    end repeat
    if q is at-least 9
        copy 0 into result
        finish function
    end if
    copy 0 into j
    repeat while j is less-than 13
        copy start into scratch-1
        add j to scratch-1
        call cget with p, scratch-1
        call cput with q, j, result
        add 1 to j
    end repeat
    call nput with q, 13
    call nput with p, start
    call dcount with p
    copy result into g_fin_d
    call cget with p, start
    copy result into g_fin_card
    copy q into g_fin_p
    copy p into g_fin_from
    copy start into g_fin_i
    call score_add with 100
    call flip_check with p
    copy 1 into result
finish function

begin function try_move takes src, idx, dest keeping keep-4 as k, keep-5 as kind with locals c, n, dn, j
    if dest is equal-to src
        copy 0 into result
        finish function
    end if
    call pile_kind with dest
    copy result into kind
    if kind is not-equal-to kd_found
        if kind is not-equal-to kd_cell
            if kind is not-equal-to kd_tab
                copy 0 into result
                finish function
            end if
        end if
    end if
    call can_pick with src, idx
    if result is equal-to 0
        copy 0 into result
        finish function
    end if
    call ncount with src
    copy result into n
    copy n into k
    subtract idx from k
    call cget with src, idx
    copy result into c
    if kind is equal-to kd_found
        if k is not-equal-to 1
            copy 0 into result
            finish function
        end if
        call can_found with c, dest
    end if
    if kind is equal-to kd_cell
        if k is not-equal-to 1
            copy 0 into result
            finish function
        end if
        call ncount with dest
        if result is equal-to 0
            copy 1 into result
        otherwise
            copy 0 into result
        end if
    end if
    if kind is equal-to kd_tab
        call can_tab with c, dest
        if result is equal-to 1
            if g_game is equal-to 1
                call max_run with dest
                if k is greater-than result
                    copy 0 into result
                otherwise
                    copy 1 into result
                end if
            end if
        end if
    end if
    if result is equal-to 0
        copy 0 into result
        finish function
    end if
    call push_undo
    call ncount with dest
    copy result into dn
    copy 0 into j
    repeat while j is less-than k
        copy idx into scratch-2
        add j to scratch-2
        call cget with src, scratch-2
        copy dn into scratch-2
        add j to scratch-2
        call cput with dest, scratch-2, result
        add 1 to j
    end repeat
    add k to dn
    call nput with dest, dn
    call nput with src, idx
    if g_game is equal-to 2
        call score_add with -1
    otherwise
        if kind is equal-to kd_found
            call score_add with 10
        otherwise
            if g_game is equal-to 0
                call pile_kind with src
                if result is equal-to kd_waste
                    call score_add with 5
                end if
                if result is equal-to kd_found
                    call score_add with -15
                end if
            end if
        end if
    end if
    call flip_check with src
    if g_game is equal-to 2
        call spider_check with dest
    end if
    call gget with k_moves
    add 1 to result
    call gput with k_moves, result
    copy 1 into result
finish function

; ---------------------------------------------------------------- stock
begin function draw_stock keeping keep-1 as n, keep-2 as j, keep-3 as top
    call ncount with 0
    copy result into n
    call push_undo
    if n is equal-to 0
        call ncount with 1
        copy result into n
        if n is equal-to 0
            copy 0 into result
            finish function
        end if
        repeat while n is greater-than 0
            subtract 1 from n
            call cget with 1, n
            copy result into top
            call ncount with 0
            call cput with 0, result, top
            call ncount with 0
            add 1 to result
            call nput with 0, result
        end repeat
        call nput with 1, 0
        if g_draw is equal-to 1
            call score_add with -100
        end if
    otherwise
        copy 0 into j
        repeat while j is less-than g_draw
            call ncount with 0
            copy result into n
            if n is equal-to 0
                stop repeating
            end if
            subtract 1 from n
            call cget with 0, n
            copy result into top
            call nput with 0, n
            call ncount with 1
            call cput with 1, result, top
            call ncount with 1
            add 1 to result
            call nput with 1, result
            add 1 to j
        end repeat
    end if
    call gget with k_moves
    add 1 to result
    call gput with k_moves, result
    copy k_none into g_sel_p
    copy 1 into result
finish function

; Spider: one card from the stock onto every column
begin function spider_deal_row keeping keep-1 as n, keep-2 as c, keep-3 as top with locals pile
    call ncount with 0
    copy result into n
    if n is less-than g_ntab
        copy 0 into result
        finish function
    end if
    call push_undo
    copy 0 into c
    repeat while c is less-than g_ntab
        call ncount with 0
        copy result into n
        subtract 1 from n
        call cget with 0, n
        copy result into top
        call nput with 0, n
        copy g_tab0 into pile
        add c to pile
        call ncount with pile
        call cput with pile, result, top
        call ncount with pile
        add 1 to result
        call nput with pile, result
        add 1 to c
    end repeat
    copy 0 into c
    repeat while c is less-than g_ntab
        copy g_tab0 into pile
        add c to pile
        call spider_check with pile
        add 1 to c
    end repeat
    call score_add with -1
    call gget with k_moves
    add 1 to result
    call gput with k_moves, result
    copy k_none into g_sel_p
    copy 1 into result
finish function

begin function stock_click
    if g_game is equal-to 2
        call spider_deal_row
        finish function
    end if
    call draw_stock
finish function

; ---------------------------------------------------------------- the deal
; build and shuffle count cards into deck
begin function make_deck takes count keeping keep-2 as i, keep-3 as j, keep-4 as t with locals tmp, suits
    copy g_draw into suits
    if suits is equal-to 3
        copy 4 into suits
    end if
    copy 0 into i
    repeat while i is less-than count
        copy 13 into scratch-1
        copy i into result
        divide result by scratch-1
        copy result into tmp
        copy remainder into t
        if count is greater-than 52
            copy suits into scratch-1
            copy tmp into result
            divide result by scratch-1
            copy remainder into tmp
        end if
        shift tmp left by 4
        add t to tmp
        copy deck into scratch-1
        copy tmp into 8 bytes at scratch-1 plus i times 8
        add 1 to i
    end repeat
    copy count into i
    subtract 1 from i
    repeat while i is greater-than 0
        call rand
        bit-and result with 2147483647
        copy i into scratch-1
        add 1 to scratch-1
        divide result by scratch-1
        copy remainder into j
        copy deck into scratch-1
        copy 8 bytes at scratch-1 plus i times 8 into t
        copy 8 bytes at scratch-1 plus j times 8 into scratch-2
        copy scratch-2 into 8 bytes at scratch-1 plus i times 8
        copy t into 8 bytes at scratch-1 plus j times 8
        subtract 1 from i
    end repeat
finish function

begin function deal_klondike keeping keep-2 as i, keep-3 as j, keep-4 as t with locals tmp, pile
    call make_deck with 52
    copy 0 into j
    copy 0 into t
    repeat while t is less-than 7
        copy t into pile
        add 6 to pile
        copy 0 into i
        repeat while i is at-most t
            copy deck into scratch-1
            copy 8 bytes at scratch-1 plus j times 8 into tmp
            call cput with pile, i, tmp
            add 1 to j
            add 1 to i
        end repeat
        call nput with pile, i
        call dput with pile, t
        add 1 to t
    end repeat
    copy 0 into i
    repeat while j is less-than 52
        copy deck into scratch-1
        copy 8 bytes at scratch-1 plus j times 8 into tmp
        call cput with 0, i, tmp
        add 1 to i
        add 1 to j
    end repeat
    call nput with 0, i
finish function

begin function deal_freecell keeping keep-2 as i, keep-3 as col with locals tmp, pile
    call make_deck with 52
    copy 0 into i
    repeat while i is less-than 52
        copy 8 into scratch-1
        copy i into result
        divide result by scratch-1
        copy remainder into col
        copy col into pile
        add 8 to pile
        copy deck into scratch-1
        copy 8 bytes at scratch-1 plus i times 8 into tmp
        call ncount with pile
        call cput with pile, result, tmp
        call ncount with pile
        add 1 to result
        call nput with pile, result
        add 1 to i
    end repeat
finish function

begin function deal_spider keeping keep-2 as i, keep-3 as j, keep-4 as c with locals tmp, pile, cnt
    call make_deck with 104
    copy 0 into j
    copy 0 into c
    repeat while c is less-than 10
        copy c into pile
        add 9 to pile
        copy 6 into cnt
        if c is at-least 4
            copy 5 into cnt
        end if
        copy 0 into i
        repeat while i is less-than cnt
            copy deck into scratch-1
            copy 8 bytes at scratch-1 plus j times 8 into tmp
            call cput with pile, i, tmp
            add 1 to j
            add 1 to i
        end repeat
        call nput with pile, cnt
        subtract 1 from cnt
        call dput with pile, cnt
        add 1 to c
    end repeat
    copy 0 into i
    repeat while j is less-than 104
        copy deck into scratch-1
        copy 8 bytes at scratch-1 plus j times 8 into tmp
        call cput with 0, i, tmp
        add 1 to i
        add 1 to j
    end repeat
    call nput with 0, i
    call gput with k_score, 500
finish function

begin function deal takes seed keeping keep-2 as i
    copy seed into g_seed
    call srand with seed
    copy 0 into i
    repeat while i is less-than k_slots
        call gput with i, 0
        add 1 to i
    end repeat
    copy 0 into undo_top
    copy 0 into fly_on
    copy 0 into g_auto
    copy 999 into g_fin_p
    copy 0 into g_won
    copy 0 into g_secs
    copy k_none into g_sel_p
    if g_game is equal-to 0
        call deal_klondike
    end if
    if g_game is equal-to 1
        call deal_freecell
    end if
    if g_game is equal-to 2
        call deal_spider
    end if
    copy 0 into result
finish function

; ---------------------------------------------------------------- finishing
begin function check_win keeping keep-1 as p
    if g_game is equal-to 2
        copy 1 into p
        repeat while p is less-than 9
            call ncount with p
            if result is less-than 13
                copy 0 into result
                finish function
            end if
            add 1 to p
        end repeat
        copy 1 into result
        finish function
    end if
    copy g_found0 into p
    add 4 to p
    repeat while p is greater-than g_found0
        subtract 1 from p
            call ncount with p
        if result is less-than 13
            copy 0 into result
            finish function
        end if
    end repeat
    copy 1 into result
finish function

; send every card that can go up to its foundation, one at a time; returns how many moved
begin function auto_up keeping keep-1 as total, keep-2 as p, keep-3 as moved with locals n, first
    copy 0 into total
    if g_game is equal-to 2
        copy 0 into result
        finish function
    end if
    copy 1 into first
    if g_game is equal-to 1
        copy 0 into first
    end if
    repeat forever
        copy 0 into moved
        copy first into p
        repeat while p is less-than g_piles
            call is_found with p
            if result is equal-to 0
                call ncount with p
                copy result into n
                if n is greater-than 0
                    subtract 1 from n
                    call cget with p, n
                    call suit_of with result
                    add g_found0 to result
                    call try_move with p, n, result
                    if result is equal-to 1
                        add 1 to moved
                        add 1 to total
                    end if
                end if
            end if
            add 1 to p
        end repeat
        if moved is equal-to 0
            stop repeating
        end if
    end repeat
    copy total into result
finish function
