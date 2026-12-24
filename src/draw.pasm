; =====================================================================
;  Plain Solitaire  -  the table: layout, hit testing, and the 2D and 3D views
;  The table is a flat plane 1000 x 870 units.  A card is 110 x 154 units.
;  2D view: the plane is scaled to fit the window.
;  3D view: the plane is tipped back and seen in perspective; every card is drawn in its own
;  flat coordinates and placed on the screen by a three-point (affine) fit of its projected corners.
; =====================================================================

use functions cairo_new_path, cairo_arc, cairo_close_path, cairo_fill_preserve, cairo_fill, cairo_stroke
use functions cairo_set_line_width, cairo_set_source_rgb, cairo_set_source_rgba, cairo_rectangle
use functions cairo_save, cairo_restore, cairo_translate, cairo_scale, cairo_rotate, cairo_select_font_face
use functions cairo_set_font_size, cairo_show_text, cairo_text_extents, cairo_move_to, cairo_line_to
use functions cairo_transform, cairo_pattern_create_linear, cairo_pattern_add_color_stop_rgb, cairo_set_source
use functions cairo_paint, cairo_pattern_destroy, cairo_clip, cairo_reset_clip
use functions gtk_widget_get_allocated_width, gtk_widget_get_allocated_height

constant k_card_w is 110
constant k_card_h is 154
constant k_top_y is 20
constant k_tab_y is 200
constant k_dy_down is 14
constant k_dy_up is 30

text t_sans is "Sans"
text g_spade is "♠"
text g_heart is "♥"
text g_diamond is "♦"
text g_club is "♣"
text pip_2 is "1016"
text pip_3 is "101316"
text pip_4 is "00200626"
text pip_5 is "0020062613"
text pip_6 is "002003230626"
text pip_7 is "00200323062611"
text pip_8 is "0020032306261115"
text pip_9 is "002002220424062613"
text pip_10 is "00200222042406261115"
text t_letter_j is "J"
text t_letter_q is "Q"
text t_letter_k is "K"

space lbl is 8 bytes
space ext is 64 bytes
space mat is 48 bytes
space pip_tab is 80 bytes
space glyph_tab is 32 bytes

number view_mode is 2
number g_tilt is 2
number g_theme is 0
number g_tx is 0
number g_ty is 0

decimal d_c500 is 500.0
decimal d_c435 is 435.0
decimal d_dist is 1150.0
decimal d_s is 1.0
decimal d_ox is 0.0
decimal d_oy is 0.0
decimal d_cx is 0.0
decimal d_cy is 0.0
decimal d_f is 1000.0
decimal d_ca is 0.7071
decimal d_sa is 0.7071
decimal d_px is 0.0
decimal d_py is 0.0
decimal d_p0x is 0.0
decimal d_p0y is 0.0
decimal d_p1x is 0.0
decimal d_p1y is 0.0
decimal d_p2x is 0.0
decimal d_p2y is 0.0
decimal d_p3x is 0.0
decimal d_p3y is 0.0
decimal d_tx is 0.0
decimal d_ty is 0.0
decimal d_ex is 0.0
decimal d_ey is 0.0
decimal d_th is 0.0
decimal d_tw is 1000.0
decimal d_thh is 870.0
decimal d_yt is 415.0
decimal d_yb is 365.0
decimal d_ym is 185.0
decimal d_i110 is 0.00909090909
decimal d_i154 is 0.00649350649

; ---------------------------------------------------------------- start-up tables
begin function draw_init
    copy glyph_tab into scratch-1
    copy g_spade into scratch-2
    copy scratch-2 into 8 bytes at scratch-1
    copy g_heart into scratch-2
    copy scratch-2 into 8 bytes at scratch-1 plus 8
    copy g_diamond into scratch-2
    copy scratch-2 into 8 bytes at scratch-1 plus 16
    copy g_club into scratch-2
    copy scratch-2 into 8 bytes at scratch-1 plus 24
    copy pip_tab into scratch-1
    copy pip_2 into scratch-2
    copy scratch-2 into 8 bytes at scratch-1
    copy pip_3 into scratch-2
    copy scratch-2 into 8 bytes at scratch-1 plus 8
    copy pip_4 into scratch-2
    copy scratch-2 into 8 bytes at scratch-1 plus 16
    copy pip_5 into scratch-2
    copy scratch-2 into 8 bytes at scratch-1 plus 24
    copy pip_6 into scratch-2
    copy scratch-2 into 8 bytes at scratch-1 plus 32
    copy pip_7 into scratch-2
    copy scratch-2 into 8 bytes at scratch-1 plus 40
    copy pip_8 into scratch-2
    copy scratch-2 into 8 bytes at scratch-1 plus 48
    copy pip_9 into scratch-2
    copy scratch-2 into 8 bytes at scratch-1 plus 56
    copy pip_10 into scratch-2
    copy scratch-2 into 8 bytes at scratch-1 plus 64
    call set_tilt with g_tilt
finish function

begin function glyph_of takes suit
    copy glyph_tab into scratch-1
    copy 8 bytes at scratch-1 plus suit times 8 into result
finish function

; tilt 0..4 = 25, 35, 45, 55, 65 degrees from flat
begin function set_tilt takes level
    copy level into g_tilt
    if level is equal-to 0
        copy 0.9063 into float-1
        copy 0.4226 into float-2
    end if
    if level is equal-to 1
        copy 0.8192 into float-1
        copy 0.5736 into float-2
    end if
    if level is equal-to 2
        copy 0.7071 into float-1
        copy 0.7071 into float-2
    end if
    if level is equal-to 3
        copy 0.5736 into float-1
        copy 0.8192 into float-2
    end if
    if level is equal-to 4
        copy 0.4226 into float-1
        copy 0.9063 into float-2
    end if
    copy float-1 into d_ca
    copy float-2 into d_sa
finish function

begin function pile_x takes p
    if g_game is equal-to 0
        if p is equal-to 0
            copy 835 into result
            finish function
        end if
        if p is equal-to 1
            copy 700 into result
            finish function
        end if
        if p is less-than 6
            copy p into result
            subtract 2 from result
            multiply result by 135
            add 25 to result
            finish function
        end if
        copy p into result
        subtract 6 from result
        multiply result by 135
        add 25 to result
        finish function
    end if
    if g_game is equal-to 1
        if p is less-than 4
            copy p into result
            add 4 to result
            multiply result by 135
            add 25 to result
            finish function
        end if
        if p is less-than 8
            copy p into result
            subtract 4 from result
            multiply result by 135
            add 25 to result
            finish function
        end if
        copy p into result
        subtract 8 from result
        multiply result by 135
        add 25 to result
        finish function
    end if
    if p is equal-to 0
        copy 1136 into result
        finish function
    end if
    if p is less-than 9
        copy p into result
        subtract 1 from result
        multiply result by 124
        add 20 to result
        finish function
    end if
    copy p into result
    subtract 9 from result
    multiply result by 124
    add 20 to result
finish function

; x of card i of pile p.  The waste sits next to the stock; when more than one card is drawn at a time the
; newest card is on the right and the earlier ones peek out to its left.
begin function card_x takes p, i keeping keep-3 as n, keep-4 as shown with locals base
    call pile_x with p
    if g_game is not-equal-to 0
        finish function
    end if
    if p is not-equal-to 1
        finish function
    end if
    copy result into base
    call ncount with 1
    copy result into n
    copy g_draw into shown
    if n is less-than shown
        copy n into shown
    end if
    if shown is less-than 1
        copy 1 into shown
    end if
    copy i into scratch-1
    copy n into scratch-2
    subtract shown from scratch-2
    subtract scratch-2 from scratch-1
    if scratch-1 is less-than 0
        copy 0 into scratch-1
    end if
    copy shown into scratch-2
    subtract 1 from scratch-2
    subtract scratch-1 from scratch-2
    multiply scratch-2 by 24
    copy base into result
    subtract scratch-2 from result
finish function

begin function card_y takes p, i with locals d
    if p is less-than g_tab0
        copy k_top_y into result
        finish function
    end if
    call dcount with p
    copy result into d
    if i is at-most d
        copy i into result
        multiply result by g_dyd
        add k_tab_y to result
        finish function
    end if
    copy d into result
    multiply result by g_dyd
    add k_tab_y to result
    copy i into scratch-1
    subtract d from scratch-1
    multiply scratch-1 by g_dyu
    add scratch-1 to result
finish function

begin function hit_test keeping keep-1 as p, keep-2 as n, keep-3 as i with locals x0, y0, y1, kind
    copy 0 into p
    repeat while p is less-than g_piles
        call pile_x with p
        copy result into x0
        call ncount with p
        copy result into n
        call pile_kind with p
        copy result into kind
        if kind is equal-to kd_waste
            if n is greater-than 0
                subtract 1 from n
                call card_x with p, n
                copy result into x0
                add 1 to n
            end if
        end if
        copy g_tx into scratch-1
        if scratch-1 is at-least x0
            add k_card_w to x0
            if scratch-1 is less-than x0
                if kind is not-equal-to kd_tab
                    copy g_ty into scratch-1
                    if scratch-1 is at-least k_top_y
                        if scratch-1 is less-than 174
                            copy n into g_hit_i
                            if g_hit_i is greater-than 0
                                subtract 1 from g_hit_i
                            end if
                            copy p into result
                            finish function
                        end if
                    end if
                otherwise
                    if n is equal-to 0
                        copy g_ty into scratch-1
                        if scratch-1 is at-least k_tab_y
                            if scratch-1 is less-than 354
                                copy 0 into g_hit_i
                                copy p into result
                                finish function
                            end if
                        end if
                    otherwise
                        copy n into i
                        repeat while i is greater-than 0
                            subtract 1 from i
                            call card_y with p, i
                            copy result into y0
                            copy y0 into y1
                            copy n into scratch-1
                            subtract 1 from scratch-1
                            if i is equal-to scratch-1
                                add k_card_h to y1
                            otherwise
                                copy i into scratch-1
                                add 1 to scratch-1
                                call card_y with p, scratch-1
                                copy result into y1
                            end if
                            copy g_ty into scratch-1
                            if scratch-1 is at-least y0
                                if scratch-1 is less-than y1
                                    copy i into g_hit_i
                                    copy p into result
                                    finish function
                                end if
                            end if
                        end repeat
                    end if
                end if
            end if
        end if
        add 1 to p
    end repeat
    copy k_none into result
finish function

; ---------------------------------------------------------------- the picture of one card (local 110 x 154)
space pt is 64 bytes
decimal d_qx is 0.0
decimal d_qy is 0.0
decimal d_w is 0.0
decimal d_h is 0.0
decimal d_dn is 1.0
decimal d_df is 1.0
decimal d_k1 is 0.0

begin function set_ink takes cr, red
    if red is equal-to 1
        call cairo_set_source_rgb with cr, 0.80, 0.07, 0.12
    otherwise
        call cairo_set_source_rgb with cr, 0.07, 0.07, 0.10
    end if
finish function

begin function rank_text takes r
    copy lbl into scratch-1
    if r is equal-to 0
        copy 65 into 1 bytes at scratch-1
        copy 0 into 1 bytes at scratch-1 plus 1
        finish function
    end if
    if r is equal-to 9
        copy 49 into 1 bytes at scratch-1
        copy 48 into 1 bytes at scratch-1 plus 1
        copy 0 into 1 bytes at scratch-1 plus 2
        finish function
    end if
    if r is equal-to 10
        copy 74 into 1 bytes at scratch-1
    end if
    if r is equal-to 11
        copy 81 into 1 bytes at scratch-1
    end if
    if r is equal-to 12
        copy 75 into 1 bytes at scratch-1
    end if
    if r is less-than 9
        copy r into scratch-2
        add 49 to scratch-2
        copy scratch-2 into 1 bytes at scratch-1
    end if
    copy 0 into 1 bytes at scratch-1 plus 1
finish function

; write str centred on (cx, cy) in the current font
begin function show_centered takes cr, str, cx, cy
    call cairo_text_extents with cr, str, ext
    copy ext into scratch-1
    copy 8 bytes at scratch-1 into float-1
    copy 8 bytes at scratch-1 plus 16 into float-2
    copy 8 bytes at scratch-1 plus 8 into float-3
    copy 8 bytes at scratch-1 plus 24 into float-4
    multiply float-2 by 0.5
    add float-2 to float-1
    multiply float-4 by 0.5
    add float-4 to float-3
    convert cx into float-5
    subtract float-1 from float-5
    convert cy into float-6
    subtract float-3 from float-6
    copy float-5 into d_tx
    copy float-6 into d_ty
    call cairo_move_to with cr, d_tx, d_ty
    call cairo_show_text with cr, str
finish function

begin function card_path takes cr
    call cairo_new_path with cr
    call cairo_arc with cr, 101.0, 9.0, 9.0, 4.71239, 6.28319
    call cairo_arc with cr, 101.0, 145.0, 9.0, 0.0, 1.5708
    call cairo_arc with cr, 9.0, 145.0, 9.0, 1.5708, 3.14159
    call cairo_arc with cr, 9.0, 9.0, 9.0, 3.14159, 4.71239
    call cairo_close_path with cr
finish function

begin function corner_index takes cr, rank, suit
    call set_ink with cr, 0
    copy 0 into result
finish function

; a suit symbol drawn as shapes, centred on (cx, cy), about 2 * size across; the colour is set by the caller
begin function draw_suit takes cr, suit, cx, cy, size, flip
    call cairo_save with cr
    convert cx into float-1
    copy float-1 into d_tx
    convert cy into float-2
    copy float-2 into d_ty
    call cairo_translate with cr, d_tx, d_ty
    if flip is equal-to 1
        call cairo_rotate with cr, 3.14159
    end if
    convert size into float-1
    copy float-1 into d_tx
    call cairo_scale with cr, d_tx, d_tx
    if suit is equal-to 1
        call cairo_new_path with cr
        call cairo_arc with cr, -0.5, -0.32, 0.52, 0.0, 6.28319
        call cairo_fill with cr
        call cairo_new_path with cr
        call cairo_arc with cr, 0.5, -0.32, 0.52, 0.0, 6.28319
        call cairo_fill with cr
        call cairo_new_path with cr
        call cairo_move_to with cr, -0.96, -0.1
        call cairo_line_to with cr, 0.96, -0.1
        call cairo_line_to with cr, 0.0, 1.0
        call cairo_close_path with cr
        call cairo_fill with cr
    end if
    if suit is equal-to 2
        call cairo_new_path with cr
        call cairo_move_to with cr, 0.0, -1.0
        call cairo_line_to with cr, 0.68, 0.0
        call cairo_line_to with cr, 0.0, 1.0
        call cairo_line_to with cr, -0.68, 0.0
        call cairo_close_path with cr
        call cairo_fill with cr
    end if
    if suit is equal-to 0
        call cairo_new_path with cr
        call cairo_arc with cr, -0.5, 0.3, 0.52, 0.0, 6.28319
        call cairo_fill with cr
        call cairo_new_path with cr
        call cairo_arc with cr, 0.5, 0.3, 0.52, 0.0, 6.28319
        call cairo_fill with cr
        call cairo_new_path with cr
        call cairo_move_to with cr, -0.96, 0.1
        call cairo_line_to with cr, 0.96, 0.1
        call cairo_line_to with cr, 0.0, -1.0
        call cairo_close_path with cr
        call cairo_fill with cr
        call cairo_new_path with cr
        call cairo_move_to with cr, -0.14, 0.4
        call cairo_line_to with cr, 0.14, 0.4
        call cairo_line_to with cr, 0.4, 1.0
        call cairo_line_to with cr, -0.4, 1.0
        call cairo_close_path with cr
        call cairo_fill with cr
    end if
    if suit is equal-to 3
        call cairo_new_path with cr
        call cairo_arc with cr, 0.0, -0.5, 0.46, 0.0, 6.28319
        call cairo_fill with cr
        call cairo_new_path with cr
        call cairo_arc with cr, -0.52, 0.2, 0.46, 0.0, 6.28319
        call cairo_fill with cr
        call cairo_new_path with cr
        call cairo_arc with cr, 0.52, 0.2, 0.46, 0.0, 6.28319
        call cairo_fill with cr
        call cairo_new_path with cr
        call cairo_move_to with cr, -0.14, 0.2
        call cairo_line_to with cr, 0.14, 0.2
        call cairo_line_to with cr, 0.4, 1.0
        call cairo_line_to with cr, -0.4, 1.0
        call cairo_close_path with cr
        call cairo_fill with cr
    end if
    call cairo_restore with cr
finish function

begin function draw_pips takes cr, rank, suit keeping keep-4 as p, keep-5 as col with locals row, px, flip
    copy pip_tab into scratch-1
    copy rank into scratch-2
    subtract 1 from scratch-2
    copy 8 bytes at scratch-1 plus scratch-2 times 8 into p
    repeat forever
        copy 1 bytes at p into col
        bit-and col with 255
        if col is equal-to 0
            stop repeating
        end if
        copy 1 bytes at p plus 1 into scratch-1
        bit-and scratch-1 with 255
        copy scratch-1 into row
        subtract 48 from col
        subtract 48 from row
        multiply col by 22
        add 33 to col
        copy col into px
        copy 0 into flip
        if row is greater-than 3
            copy 1 into flip
        end if
        copy row into scratch-1
        multiply scratch-1 by 14
        add 35 to scratch-1
        copy scratch-1 into row
        call draw_suit with cr, suit, px, row, 12, flip
        add 2 to p
    end repeat
finish function

begin function draw_face takes cr, card keeping keep-3 as rank, keep-4 as red, keep-5 as suit
    call rank_of with card
    copy result into rank
    call suit_of with card
    copy result into suit
    call is_red with card
    copy result into red
    call card_path with cr
    call cairo_set_source_rgb with cr, 0.985, 0.975, 0.945
    call cairo_fill_preserve with cr
    call cairo_set_source_rgb with cr, 0.30, 0.30, 0.33
    call cairo_set_line_width with cr, 1.6
    call cairo_stroke with cr
    call set_ink with cr, red
    call cairo_select_font_face with cr, t_sans, 0, 1
    call rank_text with rank
    call cairo_set_font_size with cr, 27.0
    call show_centered with cr, lbl, 18, 21
    call draw_suit with cr, suit, 18, 47, 10, 0
    call cairo_save with cr
    call cairo_translate with cr, 110.0, 154.0
    call cairo_rotate with cr, 3.14159
    call cairo_set_font_size with cr, 27.0
    call show_centered with cr, lbl, 18, 21
    call draw_suit with cr, suit, 18, 47, 10, 0
    call cairo_restore with cr
    if rank is equal-to 0
        call draw_suit with cr, suit, 55, 77, 34, 0
        finish function
    end if
    if rank is at-most 9
        call draw_pips with cr, rank, suit
        finish function
    end if
    call cairo_rectangle with cr, 27.0, 24.0, 56.0, 106.0
    call cairo_set_line_width with cr, 2.0
    call cairo_stroke with cr
    call cairo_set_font_size with cr, 60.0
    if rank is equal-to 10
        call show_centered with cr, t_letter_j, 55, 77
    end if
    if rank is equal-to 11
        call show_centered with cr, t_letter_q, 55, 77
    end if
    if rank is equal-to 12
        call show_centered with cr, t_letter_k, 55, 77
    end if
    call draw_suit with cr, suit, 55, 40, 11, 0
    call draw_suit with cr, suit, 55, 114, 11, 1
finish function

begin function draw_back takes cr
    call card_path with cr
    call cairo_set_source_rgb with cr, 0.12, 0.24, 0.58
    call cairo_fill_preserve with cr
    call cairo_set_source_rgb with cr, 0.93, 0.95, 1.0
    call cairo_set_line_width with cr, 1.6
    call cairo_stroke with cr
    call cairo_rectangle with cr, 9.0, 9.0, 92.0, 136.0
    call cairo_set_source_rgba with cr, 0.85, 0.90, 1.0, 0.9
    call cairo_set_line_width with cr, 2.0
    call cairo_stroke with cr
    call cairo_move_to with cr, 55.0, 24.0
    call cairo_line_to with cr, 90.0, 77.0
    call cairo_line_to with cr, 55.0, 130.0
    call cairo_line_to with cr, 20.0, 77.0
    call cairo_close_path with cr
    call cairo_stroke with cr
    call cairo_move_to with cr, 55.0, 44.0
    call cairo_line_to with cr, 74.0, 77.0
    call cairo_line_to with cr, 55.0, 110.0
    call cairo_line_to with cr, 36.0, 77.0
    call cairo_close_path with cr
    call cairo_stroke with cr
finish function

begin function draw_slot takes cr, p with locals kind
    call pile_kind with p
    copy result into kind
    call card_path with cr
    call cairo_set_source_rgba with cr, 1.0, 1.0, 1.0, 0.38
    call cairo_set_line_width with cr, 2.4
    call cairo_stroke with cr
    if kind is equal-to kd_stock
        call cairo_arc with cr, 55.0, 77.0, 24.0, 0.0, 6.28319
        call cairo_stroke with cr
    end if
    if kind is equal-to kd_found
        call cairo_set_source_rgba with cr, 1.0, 1.0, 1.0, 0.28
        copy p into scratch-1
        subtract g_found0 from scratch-1
        call draw_suit with cr, scratch-1, 55, 77, 28, 0
    end if
finish function

begin function draw_hilite takes cr
    call card_path with cr
    call cairo_set_source_rgb with cr, 1.0, 0.86, 0.15
    call cairo_set_line_width with cr, 5.0
    call cairo_stroke with cr
finish function

; ---------------------------------------------------------------- 3D projection
; table point (x, y) -> pt[slot]
begin function project takes x, y, slot
    convert x into float-1
    subtract d_c500 from float-1
    convert y into float-2
    subtract d_c435 from float-2
    copy d_sa into float-3
    multiply float-3 by float-2
    copy d_dist into float-4
    subtract float-3 from float-4
    copy d_f into float-5
    divide float-5 by float-4
    multiply float-1 by float-5
    add d_cx to float-1
    multiply float-2 by d_ca
    multiply float-2 by float-5
    add d_cy to float-2
    copy pt into scratch-1
    shift slot left by 1
    copy float-1 into 8 bytes at scratch-1 plus slot times 8
    add 1 to slot
    copy float-2 into 8 bytes at scratch-1 plus slot times 8
finish function

; add point k of pt (plus d_qx, d_qy) to the path
begin function quad_point takes cr, k, first
    copy pt into scratch-1
    shift k left by 1
    copy 8 bytes at scratch-1 plus k times 8 into float-1
    add 1 to k
    copy 8 bytes at scratch-1 plus k times 8 into float-2
    add d_qx to float-1
    add d_qy to float-2
    copy float-1 into d_tx
    copy float-2 into d_ty
    if first is equal-to 1
        call cairo_move_to with cr, d_tx, d_ty
    otherwise
        call cairo_line_to with cr, d_tx, d_ty
    end if
finish function

begin function quad_path takes cr
    call cairo_new_path with cr
    call quad_point with cr, 0, 1
    call quad_point with cr, 1, 0
    call quad_point with cr, 3, 0
    call quad_point with cr, 2, 0
    call cairo_close_path with cr
finish function

; ---------------------------------------------------------------- layout for the current window size
begin function compute_layout takes w, h
    convert w into float-1
    copy float-1 into d_w
    convert h into float-2
    copy float-2 into d_h
    convert g_tw into float-3
    copy float-3 into d_tw
    multiply float-3 by 0.5
    copy float-3 into d_c500
    convert g_th into float-4
    copy float-4 into d_thh
    multiply float-4 by 0.5
    copy float-4 into d_c435
    copy d_c435 into float-5
    subtract 20.0 from float-5
    copy float-5 into d_yt
    copy d_c435 into float-5
    subtract 70.0 from float-5
    copy float-5 into d_yb
    copy d_c435 into float-5
    subtract 250.0 from float-5
    copy float-5 into d_ym
    if view_mode is equal-to 2
        copy d_w into float-1
        divide float-1 by d_tw
        copy d_h into float-2
        divide float-2 by d_thh
        if float-2 is less-than float-1
            copy float-2 into float-1
        end if
        copy float-1 into d_s
        copy float-1 into float-3
        multiply float-3 by d_tw
        copy d_w into float-4
        subtract float-3 from float-4
        multiply float-4 by 0.5
        copy float-4 into d_ox
        copy float-1 into float-3
        multiply float-3 by d_thh
        copy d_h into float-4
        subtract float-3 from float-4
        multiply float-4 by 0.5
        copy float-4 into d_oy
        finish function
    end if
    copy d_sa into float-1
    copy float-1 into float-2
    multiply float-2 by d_yt
    copy d_dist into float-3
    add float-2 to float-3
    copy float-3 into d_df
    copy float-1 into float-2
    multiply float-2 by d_yb
    copy d_dist into float-4
    subtract float-2 from float-4
    copy float-4 into d_dn
    copy float-1 into float-5
    multiply float-5 by d_ym
    add d_dist to float-5
    multiply float-5 by d_w
    multiply float-5 by 0.49
    divide float-5 by d_c500
    copy d_yt into float-6
    divide float-6 by float-3
    copy d_yb into float-7
    divide float-7 by float-4
    add float-7 to float-6
    multiply float-6 by d_ca
    copy d_h into float-7
    multiply float-7 by 0.91
    divide float-7 by float-6
    if float-7 is less-than float-5
        copy float-7 into float-5
    end if
    copy float-5 into d_f
    copy d_w into float-1
    multiply float-1 by 0.5
    copy float-1 into d_cx
    copy d_ca into float-1
    multiply float-1 by d_yt
    multiply float-1 by float-5
    divide float-1 by d_df
    copy d_h into float-2
    multiply float-2 by 0.07
    add float-2 to float-1
    copy float-1 into d_cy
finish function

; pixel position of the mouse (d_ex, d_ey) -> table units in g_tx, g_ty
begin function to_table
    if view_mode is equal-to 2
        copy d_ex into float-1
        subtract d_ox from float-1
        divide float-1 by d_s
        copy d_ey into float-2
        subtract d_oy from float-2
        divide float-2 by d_s
        convert float-1 into scratch-1
        copy scratch-1 into g_tx
        convert float-2 into scratch-1
        copy scratch-1 into g_ty
        finish function
    end if
    copy d_ey into float-1
    subtract d_cy from float-1
    copy float-1 into float-2
    multiply float-2 by d_sa
    copy d_f into float-3
    multiply float-3 by d_ca
    add float-3 to float-2
    multiply float-1 by d_dist
    divide float-1 by float-2
    copy float-1 into float-4
    multiply float-4 by d_sa
    copy d_dist into float-5
    subtract float-4 from float-5
    copy d_ex into float-6
    subtract d_cx from float-6
    multiply float-6 by float-5
    divide float-6 by d_f
    add d_c500 to float-6
    add d_c435 to float-1
    convert float-6 into scratch-1
    copy scratch-1 into g_tx
    convert float-1 into scratch-1
    copy scratch-1 into g_ty
finish function

; ---------------------------------------------------------------- putting a card on the table
; edge = 1 for a real card (shadow and thickness in 3D), 0 for an outline
begin function begin_card takes cr, x, y, edge keeping keep-5 as xe with locals ye
    call cairo_save with cr
    if view_mode is equal-to 2
        if edge is equal-to 1
            call cairo_save with cr
            convert x into float-1
            multiply float-1 by d_s
            add d_ox to float-1
            convert y into float-2
            multiply float-2 by d_s
            add d_oy to float-2
            copy d_s into float-3
            multiply float-3 by 3.0
            add float-3 to float-1
            add float-3 to float-2
            copy float-1 into d_tx
            copy float-2 into d_ty
            call cairo_translate with cr, d_tx, d_ty
            call cairo_scale with cr, d_s, d_s
            call card_path with cr
            call cairo_set_source_rgba with cr, 0.0, 0.0, 0.0, 0.30
            call cairo_fill with cr
            call cairo_restore with cr
        end if
        convert x into float-1
        multiply float-1 by d_s
        add d_ox to float-1
        convert y into float-2
        multiply float-2 by d_s
        add d_oy to float-2
        copy float-1 into d_tx
        copy float-2 into d_ty
        call cairo_translate with cr, d_tx, d_ty
        call cairo_scale with cr, d_s, d_s
        finish function
    end if
    copy x into xe
    copy y into ye
    call project with xe, ye, 0
    add k_card_w to xe
    call project with xe, ye, 1
    subtract k_card_w from xe
    add k_card_h to ye
    call project with xe, ye, 2
    add k_card_w to xe
    call project with xe, ye, 3
    copy pt into scratch-1
    if edge is equal-to 1
        copy 8 bytes at scratch-1 plus 16 into float-1
        copy 8 bytes at scratch-1 into float-2
        subtract float-2 from float-1
        multiply float-1 by d_i110
        multiply float-1 by 5.0
        copy float-1 into d_th
        copy float-1 into float-2
        multiply float-2 by 2.0
        copy float-2 into d_qx
        copy float-2 into d_qy
        call quad_path with cr
        call cairo_set_source_rgba with cr, 0.0, 0.0, 0.0, 0.28
        call cairo_fill with cr
        copy 0.0 into float-2
        copy float-2 into d_qx
        copy d_th into float-3
        copy float-3 into d_qy
        call quad_path with cr
        call cairo_set_source_rgb with cr, 0.55, 0.55, 0.58
        call cairo_fill with cr
        copy 0.0 into float-2
        copy float-2 into d_qy
    end if
    copy pt into scratch-1
    copy mat into scratch-2
    copy 8 bytes at scratch-1 plus 16 into float-1
    copy 8 bytes at scratch-1 into float-2
    subtract float-2 from float-1
    multiply float-1 by d_i110
    copy float-1 into 8 bytes at scratch-2
    copy 8 bytes at scratch-1 plus 24 into float-1
    copy 8 bytes at scratch-1 plus 8 into float-2
    subtract float-2 from float-1
    multiply float-1 by d_i110
    copy float-1 into 8 bytes at scratch-2 plus 8
    copy 8 bytes at scratch-1 plus 32 into float-1
    copy 8 bytes at scratch-1 into float-2
    subtract float-2 from float-1
    multiply float-1 by d_i154
    copy float-1 into 8 bytes at scratch-2 plus 16
    copy 8 bytes at scratch-1 plus 40 into float-1
    copy 8 bytes at scratch-1 plus 8 into float-2
    subtract float-2 from float-1
    multiply float-1 by d_i154
    copy float-1 into 8 bytes at scratch-2 plus 24
    copy 8 bytes at scratch-1 into float-1
    copy float-1 into 8 bytes at scratch-2 plus 32
    copy 8 bytes at scratch-1 plus 8 into float-1
    copy float-1 into 8 bytes at scratch-2 plus 40
    call cairo_transform with cr, mat
finish function

begin function end_card takes cr
    call cairo_restore with cr
finish function

; start the flight of a card (already moved) from table position x, y to the top of pile dp
begin function start_fly takes card, x, y, dp
    copy card into fly_card
    copy x into fly_x
    copy y into fly_y
    copy dp into fly_dp
    copy 0 into fly_t
    copy 1 into fly_on
finish function

; one animation step; result 1 while the card is still flying
begin function fly_step
    if fly_on is equal-to 0
        copy 0 into result
        finish function
    end if
    add 1 to fly_t
    if fly_t is at-least 6
        copy 0 into fly_on
        copy 0 into result
        finish function
    end if
    copy 1 into result
finish function

; where a card of a column was before it left: face-down count d, index i
begin function run_pos_y takes p, i, d
    copy i into result
    if i is greater-than d
        copy d into result
    end if
    multiply result by g_dyd
    add k_tab_y to result
    if i is greater-than d
        copy i into scratch-1
        subtract d from scratch-1
        multiply scratch-1 by g_dyu
        add scratch-1 to result
    end if
finish function

; the flying card, drawn on top of everything
begin function draw_fly takes cr with locals x1, y1, n
    if fly_on is equal-to 0
        finish function
    end if
    call ncount with fly_dp
    copy result into n
    if n is equal-to 0
        finish function
    end if
    subtract 1 from n
    call pile_x with fly_dp
    copy result into x1
    call card_y with fly_dp, n
    copy result into y1
    ; position = start + (end - start) * t / 6, with a smooth ease-out
    copy 6 into scratch-1
    subtract fly_t from scratch-1
    copy scratch-1 into scratch-2
    multiply scratch-1 by scratch-2
    convert scratch-1 into float-3
    divide float-3 by 36.0
    copy 1.0 into float-4
    subtract float-3 from float-4
    copy x1 into scratch-1
    convert scratch-1 into float-1
    copy fly_x into scratch-1
    convert scratch-1 into float-2
    subtract float-2 from float-1
    multiply float-1 by float-4
    add float-2 to float-1
    convert float-1 into scratch-1
    copy scratch-1 into x1
    copy y1 into scratch-1
    convert scratch-1 into float-1
    copy fly_y into scratch-1
    convert scratch-1 into float-2
    subtract float-2 from float-1
    multiply float-1 by float-4
    add float-2 to float-1
    convert float-1 into scratch-1
    copy scratch-1 into y1
    call draw_card_at with cr, fly_card, 1, x1, y1
finish function

begin function draw_card_at takes cr, card, up, x, y
    call begin_card with cr, x, y, 1
    if up is equal-to 1
        call draw_face with cr, card
    otherwise
        call draw_back with cr
    end if
    call end_card with cr
finish function

begin function draw_pile takes cr, p keeping keep-3 as n, keep-4 as i, keep-5 as up with locals x, y, c, kind
    call ncount with p
    copy result into n
    if fly_on is equal-to 1
        if p is equal-to fly_dp
            subtract 1 from n
        end if
    end if
    if n is equal-to 0
        finish function
    end if
    call pile_kind with p
    copy result into kind
    copy 0 into i
    if kind is not-equal-to kd_tab
        copy n into i
        subtract 1 from i
    end if
    if kind is equal-to kd_waste
        copy g_draw into scratch-1
        copy n into i
        subtract scratch-1 from i
        if i is less-than 0
            copy 0 into i
        end if
    end if
    repeat while i is less-than n
        call cget with p, i
        copy result into c
        copy 1 into up
        if kind is equal-to kd_stock
            copy 0 into up
        end if
        if kind is equal-to kd_tab
            call dcount with p
            if i is less-than result
                copy 0 into up
            end if
        end if
        call card_x with p, i
        copy result into x
        call card_y with p, i
        copy result into y
        call begin_card with cr, x, y, 1
        if up is equal-to 1
            call draw_face with cr, c
        otherwise
            call draw_back with cr
        end if
        if g_sel_p is equal-to p
            if i is at-least g_sel_i
                call draw_hilite with cr
            end if
        end if
        call end_card with cr
        add 1 to i
    end repeat
finish function

begin function paint_background takes cr, w, h with locals pat
    convert h into float-1
    copy float-1 into d_tx
    call cairo_pattern_create_linear with 0.0, 0.0, 0.0, d_tx
    copy result into pat
    if g_theme is equal-to 0
        call cairo_pattern_add_color_stop_rgb with pat, 0.0, 0.04, 0.55, 0.58
        call cairo_pattern_add_color_stop_rgb with pat, 1.0, 0.00, 0.26, 0.29
    end if
    if g_theme is equal-to 1
        call cairo_pattern_add_color_stop_rgb with pat, 0.0, 0.10, 0.52, 0.26
        call cairo_pattern_add_color_stop_rgb with pat, 1.0, 0.03, 0.27, 0.13
    end if
    if g_theme is equal-to 2
        call cairo_pattern_add_color_stop_rgb with pat, 0.0, 0.17, 0.33, 0.66
        call cairo_pattern_add_color_stop_rgb with pat, 1.0, 0.05, 0.11, 0.30
    end if
    if g_theme is equal-to 3
        call cairo_pattern_add_color_stop_rgb with pat, 0.0, 0.58, 0.13, 0.19
        call cairo_pattern_add_color_stop_rgb with pat, 1.0, 0.27, 0.04, 0.08
    end if
    call cairo_set_source with cr, pat
    call cairo_paint with cr
    call cairo_pattern_destroy with pat
finish function

begin function draw_table_plane takes cr
    copy 0.0 into float-1
    copy float-1 into d_qx
    copy float-1 into d_qy
    call project with 0, 0, 0
    call project with g_tw, 0, 1
    call project with 0, g_th, 2
    call project with g_tw, g_th, 3
    call quad_path with cr
    call cairo_set_source_rgba with cr, 1.0, 1.0, 1.0, 0.07
    call cairo_fill_preserve with cr
    call cairo_set_source_rgba with cr, 0.0, 0.0, 0.0, 0.35
    call cairo_set_line_width with cr, 3.0
    call cairo_stroke with cr
finish function

begin function draw_table takes cr, widget keeping keep-3 as w, keep-4 as h, keep-5 as p with locals sx
    call gtk_widget_get_allocated_width with widget
    bit-and result with 4294967295
    copy result into w
    call gtk_widget_get_allocated_height with widget
    bit-and result with 4294967295
    copy result into h
    call compute_layout with w, h
    call paint_background with cr, w, h
    if view_mode is equal-to 3
        call draw_table_plane with cr
    end if
    copy 0 into p
    repeat while p is less-than g_piles
        call pile_x with p
        copy result into sx
        call card_y with p, 0
        call begin_card with cr, sx, result, 0
        call draw_slot with cr, p
        call end_card with cr
        add 1 to p
    end repeat
    copy 0 into p
    repeat while p is less-than g_piles
        call draw_pile with cr, p
        add 1 to p
    end repeat
    call draw_fly with cr
finish function

number g_sheet is 0

; developer view: every card of the pack in a grid (PLAINSOLITAIRE_SHEET=1)
begin function draw_sheet takes cr, widget keeping keep-3 as r, keep-4 as k with locals card
    call paint_background with cr, 1, 1200
    copy 0.62 into float-1
    copy float-1 into d_s
    copy 0.0 into float-1
    copy float-1 into d_ox
    copy float-1 into d_oy
    copy 2 into view_mode
    copy 0 into r
    repeat while r is less-than 4
        copy 0 into k
        repeat while k is less-than 13
            copy r into card
            shift card left by 4
            add k to card
            copy k into scratch-1
            multiply scratch-1 by 128
            add 10 to scratch-1
            copy r into scratch-2
            multiply scratch-2 by 175
            add 10 to scratch-2
            call draw_card_at with cr, card, 1, scratch-1, scratch-2
            add 1 to k
        end repeat
        add 1 to r
    end repeat
finish function
