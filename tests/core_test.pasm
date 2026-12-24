include "../src/core.pasm"
use functions printf, puts
text f_ok is "ok %d" then newline
text f_bad is "FAIL %d" then newline
share function main
number fails is 0
number seen is 0

begin function expect takes id, got, want
    if got is not-equal-to want
        call printf with f_bad, id
        add 1 to fails
    end if
    copy 0 into result
finish function

begin function main keeping keep-1 as i, keep-2 as j, keep-3 as sum with locals c
    call set_game with 0
    copy 3 into g_draw
    call deal with 5
    call ncount with 0
    call expect with 1, result, 24
    copy 0 into i
    repeat while i is less-than 7
        copy i into scratch-1
        add 6 to scratch-1
        call ncount with scratch-1
        copy i into scratch-1
        add 1 to scratch-1
        call expect with 2, result, scratch-1
        add 1 to i
    end repeat
    ; every card exactly once
    copy 0 into sum
    copy 0 into i
    repeat while i is less-than 13
        call ncount with i
        add result to sum
        add 1 to i
    end repeat
    call expect with 3, sum, 52
    ; unique check with a bitmask
    copy 0 into seen
    copy 0 into i
    repeat while i is less-than 13
        call ncount with i
        copy result into j
        repeat while j is greater-than 0
            subtract 1 from j
            call cget with i, j
            copy result into c
            call suit_of with c
            copy result into scratch-1
            shift scratch-1 left by 2
            shift scratch-1 left by 2
            call rank_of with c
            copy 13 into scratch-2
            copy scratch-1 into first-input
            ; index = suit*13 + rank
            copy c into scratch-1
            bit-and scratch-1 with 15
            call suit_of with c
            copy result into scratch-2
            multiply scratch-2 by 13
            add scratch-2 to scratch-1
            copy 1 into scratch-2
            copy scratch-1 into fourth-input
            shift scratch-2 left by fourth-input
            copy seen into scratch-1
            bit-and scratch-1 with scratch-2
            if scratch-1 is not-equal-to 0
                call printf with f_bad, 99
                add 1 to fails
            end if
            bit-or seen with scratch-2
        end repeat
        add 1 to i
    end repeat
    ; draw three and undo
    call draw_stock
    call ncount with 1
    call expect with 4, result, 3
    call ncount with 0
    call expect with 5, result, 21
    call do_undo
    call ncount with 1
    call expect with 6, result, 0
    call ncount with 0
    call expect with 7, result, 24
    ; draw until the stock is empty, then recycle
    copy 0 into i
    repeat while i is less-than 8
        call draw_stock
        add 1 to i
    end repeat
    call ncount with 0
    call expect with 8, result, 0
    call draw_stock
    call ncount with 0
    call expect with 9, result, 24
    call rules_tests
    call reset_tests
    call freecell_tests
    call spider_tests
    call printf with f_ok, fails
    copy fails into result
finish function

begin function reset_all keeping keep-1 as i
    copy 0 into i
    repeat while i is less-than k_slots
        call gput with i, 0
        add 1 to i
    end repeat
    copy 0 into undo_top
finish function

; put card c on top of pile p
begin function put takes p, c with locals n
    call ncount with p
    copy result into n
    call cput with p, n, c
    add 1 to n
    call nput with p, n
finish function

begin function rules_tests
    ; 7 of diamonds (0x26) on 8 of clubs (0x37): legal
    call reset_all
    call put with 12, 38
    call put with 11, 55
    call try_move with 12, 0, 11
    call expect with 10, result, 1
    call ncount with 11
    call expect with 11, result, 2
    call ncount with 12
    call expect with 12, result, 0
    ; same colour: 7 of hearts (0x16) on 8 of diamonds (0x27): illegal
    call reset_all
    call put with 12, 22
    call put with 11, 39
    call try_move with 12, 0, 11
    call expect with 13, result, 0
    ; wrong rank: 6 of clubs (0x35) on 8 of diamonds
    call reset_all
    call put with 12, 53
    call put with 11, 39
    call try_move with 12, 0, 11
    call expect with 14, result, 0
    ; only a king goes on an empty column
    call reset_all
    call put with 12, 12
    call try_move with 12, 0, 6
    call expect with 15, result, 1
    call reset_all
    call put with 12, 11
    call try_move with 12, 0, 6
    call expect with 16, result, 0
    ; foundations: ace of spades, then a wrong card, then the two
    call reset_all
    call put with 6, 0
    call try_move with 6, 0, 2
    call expect with 17, result, 1
    call put with 6, 1
    call try_move with 6, 0, 3
    call expect with 18, result, 0
    call try_move with 6, 0, 2
    call expect with 19, result, 1
    call gget with k_score
    call expect with 20, result, 20
    ; a run of two moves together: 9 of clubs (0x38), 8 of diamonds (0x27) onto 10 of hearts (0x19)
    call reset_all
    call put with 6, 56
    call put with 6, 39
    call put with 7, 25
    call try_move with 6, 0, 7
    call expect with 21, result, 1
    call ncount with 7
    call expect with 22, result, 3
    ; face-down cards cannot be picked up, and a face-up card turns over when it is uncovered
    call reset_all
    call put with 6, 5
    call put with 6, 39
    call put with 7, 56
    call dput with 6, 1
    call can_pick with 6, 0
    call expect with 23, result, 0
    call try_move with 6, 1, 7
    call expect with 24, result, 1
    call dcount with 6
    call expect with 25, result, 0
    call gget with k_score
    call expect with 26, result, 5
    ; undo takes the move back
    call do_undo
    call ncount with 6
    call expect with 27, result, 2
    call dcount with 6
    call expect with 28, result, 1
    ; the stock can only be drawn from, never moved to
    call reset_all
    call put with 0, 5
    call put with 7, 12
    call try_move with 7, 0, 0
    call expect with 29, result, 0
    ; auto_up
    call reset_all
    copy 0 into scratch-1
    call put with 6, 12
    copy 0 into scratch-2
    call fill_foundation with 2, 12
    call auto_up
    call expect with 30, result, 1
    call check_win
    call expect with 31, result, 0
    call fill_foundation with 3, 13
    call fill_foundation with 4, 13
    call fill_foundation with 5, 13
    call put with 2, 0
    call nput with 2, 13
    call check_win
    call expect with 32, result, 1
    copy 0 into result
finish function

begin function fill_foundation takes p, count keeping keep-3 as i
    copy 0 into i
    repeat while i is less-than count
        call put with p, i
        add 1 to i
    end repeat
    copy 0 into result
finish function

; a new game, or a restart, must leave nothing of the old game behind
begin function reset_tests keeping keep-1 as i
    copy 1 into g_draw
    call deal with 5
    call draw_stock
    call draw_stock
    call ncount with 1
    call expect with 40, result, 2
    call gget with k_moves
    call expect with 41, result, 2
    call put with 3, 7
    call gput with k_score, 55
    call deal with 5
    call ncount with 1
    call expect with 42, result, 0
    call ncount with 3
    call expect with 43, result, 0
    call gget with k_moves
    call expect with 44, result, 0
    call gget with k_score
    call expect with 45, result, 0
    call ncount with 0
    call expect with 46, result, 24
    call expect with 47, undo_top, 0
    copy 2 into i
    repeat while i is less-than 6
        call ncount with i
        call expect with 48, result, 0
        add 1 to i
    end repeat
    ; two cards at a time
    copy 2 into g_draw
    call draw_stock
    call ncount with 1
    call expect with 49, result, 2
    copy 1 into g_draw
    copy 0 into result
finish function

begin function freecell_tests keeping keep-1 as i
    call set_game with 1
    copy 1 into g_draw
    ; a deal: 8 columns of 7,7,7,7,6,6,6,6 cards, every card once
    call deal with 9
    copy 0 into i
    repeat while i is less-than 8
        copy i into scratch-1
        add 8 to scratch-1
        call ncount with scratch-1
        copy 7 into scratch-2
        if i is at-least 4
            copy 6 into scratch-2
        end if
        call expect with 60, result, scratch-2
        add 1 to i
    end repeat
    call ncount with 0
    call expect with 61, result, 0
    ; a card goes to an empty free cell, a second one does not go to the same cell
    call reset_all
    call put with 8, 5
    call put with 9, 21
    call try_move with 8, 0, 0
    call expect with 62, result, 1
    call try_move with 9, 0, 0
    call expect with 63, result, 0
    ; foundations are by suit, from pile 4
    call reset_all
    call put with 8, 0
    call try_move with 8, 0, 5
    call expect with 64, result, 0
    call try_move with 8, 0, 4
    call expect with 65, result, 1
    ; 7 of diamonds on 8 of clubs
    call reset_all
    call put with 8, 38
    call put with 9, 55
    call try_move with 8, 0, 9
    call expect with 66, result, 1
    ; any card goes on an empty column
    call reset_all
    call put with 9, 5
    call try_move with 9, 0, 8
    call expect with 67, result, 1
    ; a run is only picked up when it really is a run
    call reset_all
    call put with 8, 4
    call put with 8, 40
    call can_pick with 8, 0
    call expect with 68, result, 0
    ; moving two cards at once needs a free cell (here: one free cell, no empty column)
    call reset_all
    call put with 8, 56
    call put with 8, 39
    call put with 9, 25
    call put with 10, 12
    call put with 11, 12
    call put with 12, 12
    call put with 13, 12
    call put with 14, 12
    call put with 15, 12
    call put with 1, 12
    call put with 2, 12
    call put with 3, 12
    call try_move with 8, 0, 9
    call expect with 69, result, 1
    ; ... and with every free cell full it is refused
    call reset_all
    call put with 8, 56
    call put with 8, 39
    call put with 9, 25
    call put with 10, 12
    call put with 11, 12
    call put with 12, 12
    call put with 13, 12
    call put with 14, 12
    call put with 15, 12
    call put with 0, 12
    call put with 1, 12
    call put with 2, 12
    call put with 3, 12
    call try_move with 8, 0, 9
    call expect with 70, result, 0
    ; nothing comes back down from a foundation
    call reset_all
    call put with 4, 0
    call put with 9, 17
    call try_move with 4, 0, 9
    call expect with 71, result, 0
    ; win
    call reset_all
    call fill_foundation with 4, 13
    call fill_foundation with 5, 13
    call fill_foundation with 6, 13
    call check_win
    call expect with 72, result, 0
    call fill_foundation with 7, 13
    call check_win
    call expect with 73, result, 1
    call set_game with 0
    copy 0 into result
finish function

begin function count_suit takes suit keeping keep-2 as p, keep-3 as total, keep-4 as j
    copy 0 into total
    copy 0 into p
    repeat while p is less-than g_piles
        call ncount with p
        copy result into j
        repeat while j is greater-than 0
            subtract 1 from j
            call cget with p, j
            call suit_of with result
            if result is equal-to suit
                add 1 to total
            end if
        end repeat
        add 1 to p
    end repeat
    copy total into result
finish function

begin function spider_tests keeping keep-1 as i
    call set_game with 2
    copy 1 into g_draw
    call deal with 3
    call ncount with 0
    call expect with 80, result, 50
    copy 0 into i
    repeat while i is less-than 10
        copy i into scratch-1
        add 9 to scratch-1
        call ncount with scratch-1
        copy 6 into scratch-2
        if i is at-least 4
            copy 5 into scratch-2
        end if
        call expect with 81, result, scratch-2
        add 1 to i
    end repeat
    call count_suit with 0
    call expect with 82, result, 104
    call gget with k_score
    call expect with 83, result, 500
    ; four suits: 26 cards of each
    copy 3 into g_draw
    call deal with 3
    call count_suit with 1
    call expect with 84, result, 26
    call count_suit with 3
    call expect with 85, result, 26
    copy 1 into g_draw
    ; any suit goes on the next rank up: 6 of spades, 6 of hearts on 7 of spades
    call reset_all
    call put with 9, 5
    call put with 10, 6
    call put with 11, 21
    call try_move with 9, 0, 10
    call expect with 86, result, 1
    call reset_all
    call put with 10, 6
    call put with 11, 21
    call try_move with 11, 0, 10
    call expect with 87, result, 1
    ; wrong rank
    call reset_all
    call put with 9, 4
    call put with 10, 6
    call try_move with 9, 0, 10
    call expect with 88, result, 0
    ; a run moves only when it is all one suit
    call reset_all
    call put with 9, 6
    call put with 9, 21
    call can_pick with 9, 0
    call expect with 89, result, 0
    call reset_all
    call put with 9, 6
    call put with 9, 5
    call can_pick with 9, 0
    call expect with 90, result, 1
    ; nothing goes to the stock or to a finished-run slot
    call reset_all
    call put with 9, 5
    call try_move with 9, 0, 0
    call expect with 91, result, 0
    call try_move with 9, 0, 3
    call expect with 92, result, 0
    ; king down to ace of one suit leaves the table
    call reset_all
    copy 12 into i
    repeat while i is greater-than 0
        call put with 9, i
        subtract 1 from i
    end repeat
    call put with 10, 0
    call try_move with 10, 0, 9
    call expect with 93, result, 1
    call ncount with 9
    call expect with 94, result, 0
    call ncount with 1
    call expect with 95, result, 13
    call gget with k_score
    call expect with 96, result, 100
    ; the stock puts one card on every column
    call reset_all
    copy 0 into i
    repeat while i is less-than 10
        call put with 0, i
        add 1 to i
    end repeat
    call spider_deal_row
    call expect with 97, result, 1
    call ncount with 0
    call expect with 98, result, 0
    call ncount with 18
    call expect with 99, result, 1
    ; win
    call reset_all
    copy 1 into i
    repeat while i is less-than 9
        call nput with i, 13
        add 1 to i
    end repeat
    call check_win
    call expect with 100, result, 1
    call nput with 5, 12
    call check_win
    call expect with 101, result, 0
    call set_game with 0
    copy 0 into result
finish function
