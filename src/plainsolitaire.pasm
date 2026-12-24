; =====================================================================
;  Plain Solitaire  -  Klondike, FreeCell and Spider for Linux, written in Plainasm
;  Version 0.3.2
;
;  One game, two views of the same table:  2D (flat, scaled to the window) and 3D (tipped back, in perspective).
;  GTK 3 and Cairo only.  Wayland ready: no X11 calls.
;
;  F2 new game   F3 move cards up   F5 2D view   F6 3D view   Page Up / Page Down tilt the 3D table
;  Backspace or Ctrl+Z undo   Escape lets go of a picked card   F1 rules
;  Click a card to pick it up, click where it should go.  Double-click or right-click sends a card to its foundation.
; =====================================================================

; libraries: gtk+-3.0 cairo

include "core.pasm"
include "draw.pasm"

use functions gtk_init, gtk_main, gtk_main_quit, gtk_widget_show_all, g_set_prgname, g_set_application_name
use functions gtk_window_new, gtk_window_set_title, gtk_window_set_default_size, g_signal_connect_data
use functions gtk_box_new, gtk_box_pack_start, gtk_container_add, gtk_drawing_area_new, gtk_widget_add_events
use functions gtk_widget_queue_draw, gtk_menu_bar_new, gtk_menu_new, gtk_menu_item_new_with_label
use functions gtk_menu_item_set_submenu, gtk_menu_shell_append, gtk_separator_menu_item_new
use functions gtk_radio_menu_item_new_with_label, gtk_radio_menu_item_new_with_label_from_widget
use functions gtk_check_menu_item_set_active, gtk_check_menu_item_get_active, gtk_label_new, gtk_label_set_text
use functions gtk_button_new_with_label, gtk_widget_set_tooltip_text, gtk_widget_set_size_request
use functions gtk_message_dialog_new, gtk_dialog_run, gtk_widget_destroy, gtk_dialog_new, gtk_dialog_add_button
use functions gtk_dialog_get_content_area, gtk_entry_new, gtk_entry_set_text, gtk_entry_get_text
use functions gtk_entry_set_activates_default, gtk_dialog_set_default_response, gtk_window_set_transient_for
use functions gtk_window_set_modal, gtk_window_set_default_icon_from_file, gtk_about_dialog_new
use functions gtk_about_dialog_set_program_name, gtk_about_dialog_set_version, gtk_about_dialog_set_comments
use functions gtk_about_dialog_set_copyright, gtk_about_dialog_set_logo, gtk_about_dialog_set_website
use functions gdk_pixbuf_new_from_file, gdk_pixbuf_new_from_file_at_scale, gtk_widget_set_margin_start, gtk_widget_set_margin_end
use functions gtk_label_set_xalign, gtk_widget_set_hexpand, gtk_widget_grab_focus, gtk_widget_set_can_focus
use functions g_timeout_add, g_get_user_config_dir, g_mkdir_with_parents, g_file_set_contents, g_file_get_contents
use functions g_free, snprintf, gtk_menu_item_set_label, gtk_widget_set_sensitive, gtk_widget_set_visible, atoi, readlink, strrchr, access, getenv, gtk_window_present

constant icon_info is 0
constant icon_question is 2
constant buttons_ok is 1
constant buttons_yes_no is 4
constant event_mask is 256

text app_name is "plainsolitaire"
text app_title is "Plain Solitaire"
text t_title is "Plain Solitaire 0.3.2"
text s_destroy is "destroy"
text s_draw is "draw"
text s_press is "button-press-event"
text s_key is "key-press-event"
text s_activate is "activate"
text s_toggled is "toggled"
text s_clicked is "clicked"
text t_ps is "%s"
text t_proc_exe is "/proc/self/exe"
text t_fmt_icon is "%s/../icon/LillySolitaire.png"
text t_fmt_settings_dir is "%s/plainsolitaire"
text t_fmt_settings is "%s/plainsolitaire/settings"
text t_fmt_code is "%d"
text t_fmt_left is "Klondike     Pile: %d cards     Move: %d     Score: %d"
text t_fmt_left_fc is "FreeCell     Free cells: %d     Move: %d     Score: %d"
text t_fmt_left_sp is "Spider     Stock: %d cards     Move: %d     Score: %d"
text t_fmt_mid is "Game: %d     Time: %02d:%02d"
text t_fmt_right is "%s     %s"
text t_fmt_win is "You won!" then newline then newline then "Score %d in %d:%02d" then newline then newline then "Play another game?"
text t_view2 is "2D view"
text t_view3 is "3D view"
text t_ready is "Ready"
text t_env_game is "PLAINSOLITAIRE_GAME"
text t_env_demo is "PLAINSOLITAIRE_DEMO"
text t_env_sheet is "PLAINSOLITAIRE_SHEET"

text m_game is "Game"
text m_type is "Difficulty"
text m_view is "View"
text m_help is "Help"
text mi_new is "New game          F2"
text mi_restart is "Restart this game"
text mi_select is "Select game number..."
text mi_undo is "Undo          Backspace"
text mi_up is "Move cards up          F3"
text mi_draw1 is "One card  (easiest)"
text mi_draw2 is "Two cards"
text mi_draw3 is "Three cards  (hardest)"
text t_type1 is "One card"
text t_type2 is "Two cards"
text t_type3 is "Three cards"
text t_stype1 is "One suit"
text t_stype2 is "Two suits"
text t_stype3 is "Four suits"
text t_ftype is "Standard rules"
text m_games is "Game type"
text mi_g0 is "Klondike"
text mi_g1 is "FreeCell"
text mi_g2 is "Spider"
text lb_k1 is "One card  (easiest)"
text lb_k2 is "Two cards"
text lb_k3 is "Three cards  (hardest)"
text lb_s1 is "One suit  (easiest)"
text lb_s2 is "Two suits"
text lb_s3 is "Four suits  (hardest)"
text lb_f1 is "Standard rules"
text mi_quit is "Quit          Ctrl+Q"
text mi_2d is "2D view          F5"
text mi_3d is "3D view          F6"
text mi_tilt_more is "Tilt the table back          Page Up"
text mi_tilt_less is "Tilt the table forward          Page Down"
text mi_theme0 is "Table: teal"
text mi_theme1 is "Table: green felt"
text mi_theme2 is "Table: blue"
text mi_theme3 is "Table: burgundy"
text mi_rules is "How to play          F1"
text mi_about is "About Plain Solitaire"

text b_new is "New"
text b_undo is "Undo"
text b_up is "Cards up"
text b_2d is "2D"
text b_3d is "3D"
text b_tilt_less is "Tilt -"
text b_tilt_more is "Tilt +"
text tip_new is "Deal a new game (F2)"
text tip_undo is "Take back the last move (Backspace)"
text tip_up is "Send every card that can go up to its foundation (F3)"
text tip_2d is "Flat view of the table (F5)"
text tip_3d is "Tipped table in perspective (F6)"
text tip_tilt_less is "Bring the table forward (Page Down)"
text tip_tilt_more is "Tip the table back (Page Up)"

text t_ask_new is "Start a new game?" then newline then newline then "The game in progress will be lost."
text t_ask_title is "Select game"
text t_ask_ok is "OK"
text t_ask_cancel is "Cancel"
text t_about_version is "0.3.2"
text t_about_comments is "A solitaire card game for Linux." then newline then "A flat 2D table and a tipped 3D table." then newline then "Written in Plainasm with GTK 3 and Cairo." then newline then "Free for the Linux community."
text t_about_copy is "Copyright Anatolica Consulting LLC.  Author: Dr. Eric Oliver Flores Toro." then newline then "Plainasm is copyright Anatolica Consulting LLC.  info@anatolicaconsulting.com"
text t_rules is "Klondike" then newline then newline then "Build the four foundations (top right) up from Ace to King, one suit each." then newline then "On the seven columns, build down in alternating colours: a red 6 goes on a black 7." then newline then "Only a King, or a run starting with a King, can go on an empty column." then newline then "Click the stock (top left) to turn cards over; click the empty stock to turn the waste pile back." then newline then newline then "Click a card to pick it up (a run of cards comes with it), then click where it goes." then newline then "Double-click or right-click sends a card to its foundation." then newline then "F3 sends every card that can go up." then newline then newline then "Difficulty (menu): one card at a time is the easiest, three at a time is the hardest." then newline then "Choosing another type starts a new game." then newline then newline then "Scoring: 10 for a card to a foundation, 5 for a card from the waste to a column," then newline then "5 for turning over a column card, -15 for taking a card back down from a foundation," then newline then "-100 for turning the waste over in draw-one games."
text t_rules_fc is "FreeCell" then newline then newline then "All 52 cards are dealt face up into eight columns. Every card can be seen from the start, so skill matters more than luck." then newline then "Build the four foundations (top left) up from Ace to King, one suit each." then newline then "On the columns, build down in alternating colours: a red 6 goes on a black 7." then newline then "The four free cells (top right) each hold one card for as long as you need." then newline then "Any card may go on an empty column." then newline then "You may move several cards at once if they form a run and you have room: the number you can move is (empty free cells + 1) times 2 for each empty column." then newline then newline then "Click a card to pick it up, then click where it goes. Double-click or right-click sends a card to its foundation. F3 sends every card that can go up."
text t_rules_sp is "Spider" then newline then newline then "Two packs, 104 cards, ten columns. Build down in rank on any card: a 6 of any suit goes on a 7 of any suit." then newline then "Only a run of one suit, going down, can be picked up and moved together." then newline then "A full run of one suit from King down to Ace leaves the table. Take all eight away to win." then newline then "Click the stock (top right) to put one new card on every column." then newline then "Any card or run may go on an empty column." then newline then newline then "Difficulty (menu): one suit is the easiest, four suits the hardest." then newline then "Score: 500 to start, -1 for every move, +100 for every finished run."
text t_ctl is "Keys: F2 new, F3 cards up, F5 2D, F6 3D, Page Up/Down tilt, Backspace undo, Esc let go, F1 this help."

space exe_dir is 4300 bytes
space icon_buf is 4300 bytes
space path_buf is 4300 bytes
space text_buf is 512 bytes
space status_buf is 256 bytes
number window is 0
number area is 0
number label_left is 0
number label_mid is 0
number label_right is 0
number radio_view2 is 0
number radio_view3 is 0
number radio_draw1 is 0
number radio_game0 is 0
number radio_game1 is 0
number radio_game2 is 0
number radio_draw2 is 0
number radio_draw3 is 0
number radio_theme is 0
number loading is 1
number code_hold is 0

; ---------------------------------------------------------------- small helpers
begin function show_dialog takes words, kind keeping keep-3 as pop_up
    call gtk_message_dialog_new with window, 1, kind, buttons_ok, t_ps, words
    copy result into pop_up
    call gtk_dialog_run with pop_up
    call gtk_widget_destroy with pop_up
finish function

begin function ask_yes_no takes words keeping keep-2 as pop_up with locals answer
    call gtk_message_dialog_new with window, 1, icon_question, buttons_yes_no, t_ps, words
    copy result into pop_up
    call gtk_dialog_run with pop_up
    bit-and result with 4294967295
    copy result into answer
    call gtk_widget_destroy with pop_up
    if answer is equal-to 4294967288
        copy 1 into result
    otherwise
        copy 0 into result
    end if
finish function

begin function update_status keeping keep-1 as a, keep-2 as b, keep-3 as c, keep-4 as fmt
    copy t_fmt_left into fmt
    call ncount with 0
    copy result into a
    if g_game is equal-to 1
        copy t_fmt_left_fc into fmt
        copy 0 into a
        copy 0 into b
        repeat while b is less-than 4
            call ncount with b
            if result is equal-to 0
                add 1 to a
            end if
            add 1 to b
        end repeat
    end if
    if g_game is equal-to 2
        copy t_fmt_left_sp into fmt
    end if
    call gget with k_moves
    copy result into b
    call gget with k_score
    copy result into c
    call snprintf with status_buf, 256, fmt, a, b, c
    call gtk_label_set_text with label_left, status_buf
    copy g_secs into a
    copy a into scratch-1
    copy 60 into scratch-2
    copy scratch-1 into result
    divide result by scratch-2
    copy result into b
    copy remainder into c
    call snprintf with status_buf, 256, t_fmt_mid, g_seed, b, c
    call gtk_label_set_text with label_mid, status_buf
    copy t_view2 into scratch-1
    if view_mode is equal-to 3
        copy t_view3 into scratch-1
    end if
    copy t_type1 into scratch-2
    if g_game is equal-to 0
        if g_draw is equal-to 2
            copy t_type2 into scratch-2
        end if
        if g_draw is equal-to 3
            copy t_type3 into scratch-2
        end if
    end if
    if g_game is equal-to 1
        copy t_ftype into scratch-2
    end if
    if g_game is equal-to 2
        copy t_stype1 into scratch-2
        if g_draw is equal-to 2
            copy t_stype2 into scratch-2
        end if
        if g_draw is equal-to 3
            copy t_stype3 into scratch-2
        end if
    end if
    call snprintf with status_buf, 256, t_fmt_right, scratch-1, scratch-2
    call gtk_label_set_text with label_right, status_buf
finish function

begin function refresh
    call update_status
    call gtk_widget_queue_draw with area
finish function

; ---------------------------------------------------------------- saved choices
begin function settings_path takes buffer keeping keep-2 as dir
    call g_get_user_config_dir
    copy result into dir
    call snprintf with buffer, 4300, t_fmt_settings, dir
finish function

begin function save_settings keeping keep-1 as dir, keep-2 as code
    call g_get_user_config_dir
    copy result into dir
    call snprintf with path_buf, 4300, t_fmt_settings_dir, dir
    call g_mkdir_with_parents with path_buf, 493
    copy g_game into code
    multiply code by 10
    add view_mode to code
    multiply code by 1000
    copy g_tilt into scratch-1
    multiply scratch-1 by 100
    add scratch-1 to code
    copy g_draw into scratch-1
    multiply scratch-1 by 10
    add scratch-1 to code
    add g_theme to code
    call snprintf with text_buf, 512, t_fmt_code, code
    call settings_path with path_buf
    call g_file_set_contents with path_buf, text_buf, -1, 0
finish function

begin function load_settings keeping keep-1 as code, keep-2 as part, keep-3 as rest with locals contents
    copy 0 into contents
    call settings_path with path_buf
    call g_file_get_contents with path_buf, address-of contents, 0, 0
    bit-and result with 4294967295
    if result is equal-to 0
        finish function
    end if
    call atoi with contents
    bit-and result with 4294967295
    copy result into code
    call g_free with contents
    copy 10000 into scratch-2
    copy code into result
    divide result by scratch-2
    copy result into part
    copy remainder into rest
    if part is at-most 2
        call set_game with part
    end if
    copy 1000 into scratch-2
    copy rest into result
    divide result by scratch-2
    copy result into part
    copy remainder into rest
    if part is equal-to 3
        copy 3 into view_mode
    end if
    copy 100 into scratch-2
    copy rest into result
    divide result by scratch-2
    copy result into part
    copy remainder into rest
    if part is at-most 4
        call set_tilt with part
    end if
    copy 10 into scratch-2
    copy rest into result
    divide result by scratch-2
    copy result into part
    copy remainder into rest
    if part is at-least 1
        if part is at-most 3
            copy part into g_draw
        end if
    end if
    if rest is at-most 3
        copy rest into g_theme
    end if
finish function

; ---------------------------------------------------------------- playing
begin function start_game takes seed
    call deal with seed
    call refresh
finish function

begin function new_random_game
    call time with 0
    copy 1000000 into scratch-2
    divide result by scratch-2
    add 1 to remainder
    call start_game with remainder
finish function

begin function confirm_abandon
    call gget with k_moves
    if result is equal-to 0
        copy 1 into result
        finish function
    end if
    if g_won is equal-to 1
        copy 1 into result
        finish function
    end if
    call ask_yes_no with t_ask_new
finish function

begin function after_move keeping keep-1 as won with locals mins, secs
    if fly_on is equal-to 1
        finish function
    end if
    if g_fin_p is not-equal-to k_none
        call refresh
        finish function
    end if
    call check_win
    if result is equal-to 1
        if g_won is equal-to 0
            copy 1 into g_won
            call refresh
            call gget with k_score
            copy result into won
            copy g_secs into result
            copy 60 into scratch-2
            divide result by scratch-2
            copy result into mins
            copy remainder into secs
            call snprintf with text_buf, 512, t_fmt_win, won, mins, secs
            call ask_yes_no with text_buf
            if result is equal-to 1
                call new_random_game
            end if
            finish function
        end if
    end if
    call can_finish
    if result is equal-to 1
        copy 1 into g_auto
    end if
    call refresh
finish function

begin function send_up takes p, i with locals c
    if g_game is equal-to 2
        copy 0 into result
        finish function
    end if
    call cget with p, i
    copy result into c
    call suit_of with c
    add g_found0 to result
    call try_move with p, i, result
finish function

begin function click_card takes p, i, double with locals ok
    if g_won is equal-to 1
        finish function
    end if
    if p is equal-to k_none
        copy k_none into g_sel_p
        finish function
    end if
    call pile_kind with p
    if result is equal-to kd_stock
        call stock_click
        copy k_none into g_sel_p
        finish function
    end if
    if double is equal-to 1
        if g_sel_p is not-equal-to k_none
            call send_up with g_sel_p, g_sel_i
            copy k_none into g_sel_p
        end if
        finish function
    end if
    if g_sel_p is not-equal-to k_none
        if g_sel_p is equal-to p
            if g_sel_i is equal-to i
                finish function
            end if
        end if
        call try_move with g_sel_p, g_sel_i, p
        copy result into ok
        copy k_none into g_sel_p
        if ok is equal-to 1
            finish function
        end if
    end if
    call can_pick with p, i
    if result is equal-to 1
        copy p into g_sel_p
        copy i into g_sel_i
    end if
finish function

begin function on_press takes widget, event, data keeping keep-4 as kind, keep-5 as button with locals pile, idx
    copy 4 bytes at event into kind
    if kind is not-equal-to 4
        if kind is not-equal-to 5
            copy 0 into result
            finish function
        end if
    end if
    copy 4 bytes at event plus 52 into button
    copy 8 bytes at event plus 24 into float-1
    copy float-1 into d_ex
    copy 8 bytes at event plus 32 into float-1
    copy float-1 into d_ey
    call to_table
    call hit_test
    copy result into pile
    copy g_hit_i into idx
    if button is equal-to 3
        if kind is equal-to 4
            call can_pick with pile, idx
            if result is equal-to 1
                call send_up with pile, idx
            end if
            copy k_none into g_sel_p
            call after_move
        end if
        copy 1 into result
        finish function
    end if
    if button is not-equal-to 1
        copy 0 into result
        finish function
    end if
    if kind is equal-to 5
        call click_card with pile, idx, 1
    otherwise
        call click_card with pile, idx, 0
    end if
    call after_move
    copy 1 into result
finish function

; can the game be finished by sending cards up? (everything is face up and in order)
begin function can_finish keeping keep-1 as q, keep-2 as n with locals first
    if g_game is equal-to 2
        copy 0 into result
        finish function
    end if
    if g_game is equal-to 0
        call ncount with 0
        if result is greater-than 0
            copy 0 into result
            finish function
        end if
        call ncount with 1
        if result is greater-than 0
            copy 0 into result
            finish function
        end if
    end if
    copy g_tab0 into q
    repeat while q is less-than g_piles
        call dcount with q
        if result is greater-than 0
            copy 0 into result
            finish function
        end if
        call ncount with q
        if result is greater-than 0
            call can_pick with q, 0
            if result is equal-to 0
                copy 0 into result
                finish function
            end if
        end if
        add 1 to q
    end repeat
    copy 1 into result
finish function

; send one card up and start its flight; result 1 when a card moved
begin function auto_step keeping keep-1 as q, keep-2 as n, keep-3 as c, keep-4 as fx, keep-5 as fy with locals dest
    copy 1 into q
    if g_game is equal-to 1
        copy 0 into q
    end if
    repeat while q is less-than g_piles
        call is_found with q
        if result is equal-to 0
            call ncount with q
            copy result into n
            if n is greater-than 0
                subtract 1 from n
                call cget with q, n
                copy result into c
                call suit_of with c
                add g_found0 to result
                copy result into dest
                call card_x with q, n
                copy result into fx
                call card_y with q, n
                copy result into fy
                call try_move with q, n, dest
                if result is equal-to 1
                    call start_fly with c, fx, fy, dest
                    copy 1 into result
                    finish function
                end if
            end if
        end if
        add 1 to q
    end repeat
    copy 0 into result
finish function

; every 30 ms: advance the flying card, or send the next card up
; developer test: a Klondike where every suit is a complete King-to-Ace column (PLAINSOLITAIRE_DEMO=1)
begin function demo_setup keeping keep-1 as s, keep-2 as r, keep-3 as q
    call set_game with 0
    call deal with 1
    copy 0 into q
    repeat while q is less-than g_piles
        call nput with q, 0
        call dput with q, 0
        add 1 to q
    end repeat
    copy 0 into s
    repeat while s is less-than 4
        copy 0 into r
        repeat while r is less-than 13
            copy 12 into scratch-1
            subtract r from scratch-1
            copy s into scratch-2
            shift scratch-2 left by 4
            add scratch-2 to scratch-1
            copy s into q
            add 6 to q
            call cput with q, r, scratch-1
            add 1 to r
        end repeat
        copy s into q
        add 6 to q
        call nput with q, 13
        add 1 to s
    end repeat
    copy 1 into g_auto
finish function

begin function on_fly keeping keep-1 as won with locals fx, fy
    if fly_on is equal-to 1
        call fly_step
        call refresh
        if fly_on is equal-to 0
            call after_move
        end if
        copy 1 into result
        finish function
    end if
    if g_fin_p is not-equal-to k_none
        call run_pos_y with g_fin_from, g_fin_i, g_fin_d
        copy result into fy
        call card_x with g_fin_from, g_fin_i
        copy result into fx
        call start_fly with g_fin_card, fx, fy, g_fin_p
        copy k_none into g_fin_p
        call refresh
        copy 1 into result
        finish function
    end if
    if g_auto is equal-to 1
        call auto_step
        if result is equal-to 0
            copy 0 into g_auto
        otherwise
            call refresh
        end if
    end if
    copy 1 into result
finish function

begin function on_tick
    if g_won is equal-to 0
        add 1 to g_secs
        call update_status
    end if
    copy 1 into result
finish function

; ---------------------------------------------------------------- views
begin function set_view takes mode
    copy mode into view_mode
    call refresh
finish function

; the game type changes the whole game, so it starts a new one (after asking, when a game is in progress)
begin function set_draw takes cards
    if cards is equal-to g_draw
        finish function
    end if
    call confirm_abandon
    if result is equal-to 0
        copy 1 into loading
        call sync_menus
        copy 0 into loading
        finish function
    end if
    copy cards into g_draw
    call new_random_game
finish function

; a different game: a new table (after asking, when a game is in progress)
begin function choose_game takes game
    if game is equal-to g_game
        finish function
    end if
    call confirm_abandon
    if result is equal-to 0
        copy 1 into loading
        call sync_menus
        copy 0 into loading
        finish function
    end if
    call set_game with game
    call sync_menus
    call new_random_game
finish function

begin function tilt_by takes step with locals level
    copy g_tilt into level
    add step to level
    if level is less-than 0
        copy 0 into level
    end if
    if level is greater-than 4
        copy 4 into level
    end if
    call set_tilt with level
    if view_mode is equal-to 3
        call refresh
    end if
finish function

; ---------------------------------------------------------------- dialogs
begin function ask_game_number keeping keep-1 as dialog, keep-2 as entry, keep-3 as answer with locals content
    call gtk_dialog_new
    copy result into dialog
    call gtk_window_set_title with dialog, t_ask_title
    call gtk_window_set_transient_for with dialog, window
    call gtk_window_set_modal with dialog, 1
    call gtk_dialog_add_button with dialog, t_ask_cancel, -6
    call gtk_dialog_add_button with dialog, t_ask_ok, -5
    call gtk_dialog_set_default_response with dialog, -5
    call gtk_dialog_get_content_area with dialog
    copy result into content
    call gtk_entry_new
    copy result into entry
    call snprintf with text_buf, 512, t_fmt_code, g_seed
    call gtk_entry_set_text with entry, text_buf
    call gtk_entry_set_activates_default with entry, 1
    call gtk_widget_set_margin_start with entry, 16
    call gtk_widget_set_margin_end with entry, 16
    call gtk_box_pack_start with content, entry, 1, 1, 12
    call gtk_widget_show_all with dialog
    call gtk_dialog_run with dialog
    bit-and result with 4294967295
    copy result into answer
    if answer is equal-to 4294967291
        call gtk_entry_get_text with entry
        call atoi with result
        bit-and result with 4294967295
        if result is greater-than 0
            call gtk_widget_destroy with dialog
            call start_game with result
            finish function
        end if
    end if
    call gtk_widget_destroy with dialog
finish function

begin function show_about keeping keep-1 as dialog, keep-2 as pix
    call gtk_about_dialog_new
    copy result into dialog
    call gtk_about_dialog_set_program_name with dialog, app_title
    call gtk_about_dialog_set_version with dialog, t_about_version
    call gtk_about_dialog_set_comments with dialog, t_about_comments
    call gtk_about_dialog_set_copyright with dialog, t_about_copy
    call snprintf with icon_buf, 4300, t_fmt_icon, exe_dir
    call gdk_pixbuf_new_from_file_at_scale with icon_buf, 96, 96, 1, 0
    copy result into pix
    if pix is not-equal-to 0
        call gtk_about_dialog_set_logo with dialog, pix
    end if
    call gtk_window_set_transient_for with dialog, window
    call gtk_dialog_run with dialog
    call gtk_widget_destroy with dialog
finish function

begin function show_rules
    if g_game is equal-to 1
        call show_dialog with t_rules_fc, icon_info
        finish function
    end if
    if g_game is equal-to 2
        call show_dialog with t_rules_sp, icon_info
        finish function
    end if
    call show_dialog with t_rules, icon_info
finish function

; ---------------------------------------------------------------- menus and keys
begin function do_command takes code with locals ok
    if code is equal-to 1
        call confirm_abandon
        if result is equal-to 1
            call new_random_game
        end if
        finish function
    end if
    if code is equal-to 2
        call confirm_abandon
        if result is equal-to 1
            call start_game with g_seed
        end if
        finish function
    end if
    if code is equal-to 3
        call ask_game_number
        finish function
    end if
    if code is equal-to 4
        call do_undo
        call refresh
        finish function
    end if
    if code is equal-to 5
        call auto_up
        copy k_none into g_sel_p
        call after_move
        finish function
    end if
    if code is equal-to 6
        call set_draw with 1
        finish function
    end if
    if code is equal-to 7
        call set_draw with 3
        finish function
    end if
    if code is equal-to 23
        call set_draw with 2
        finish function
    end if
    if code is equal-to 30
        call choose_game with 0
        finish function
    end if
    if code is equal-to 31
        call choose_game with 1
        finish function
    end if
    if code is equal-to 32
        call choose_game with 2
        finish function
    end if
    if code is equal-to 8
        call save_settings
        call gtk_main_quit
        finish function
    end if
    if code is equal-to 10
        call set_view with 2
        finish function
    end if
    if code is equal-to 11
        call set_view with 3
        finish function
    end if
    if code is equal-to 12
        call tilt_by with 1
        finish function
    end if
    if code is equal-to 13
        call tilt_by with -1
        finish function
    end if
    if code is at-least 14
        if code is at-most 17
            copy code into g_theme
            subtract 14 from g_theme
            call refresh
            finish function
        end if
    end if
    if code is equal-to 20
        call show_rules
        finish function
    end if
    if code is equal-to 21
        call show_about
        finish function
    end if
    if code is equal-to 22
        copy k_none into g_sel_p
        call refresh
    end if
finish function

begin function on_menu_item takes item, code
    call do_command with code
finish function

begin function on_radio takes item, code
    call gtk_check_menu_item_get_active with item
    bit-and result with 4294967295
    if result is equal-to 0
        finish function
    end if
    if loading is equal-to 1
        finish function
    end if
    call do_command with code
finish function

begin function on_button takes button, code
    call do_command with code
finish function

begin function on_key takes widget, event, data keeping keep-4 as key, keep-5 as state
    copy 4 bytes at event plus 28 into key
    copy 4 bytes at event plus 24 into state
    bit-and state with 4
    if key is equal-to 65471
        call do_command with 1
        copy 1 into result
        finish function
    end if
    if key is equal-to 65472
        call do_command with 5
        copy 1 into result
        finish function
    end if
    if key is equal-to 65474
        call do_command with 10
        call gtk_check_menu_item_set_active with radio_view2, 1
        copy 1 into result
        finish function
    end if
    if key is equal-to 65475
        call do_command with 11
        call gtk_check_menu_item_set_active with radio_view3, 1
        copy 1 into result
        finish function
    end if
    if key is equal-to 65365
        call do_command with 12
        copy 1 into result
        finish function
    end if
    if key is equal-to 65366
        call do_command with 13
        copy 1 into result
        finish function
    end if
    if key is equal-to 65470
        call do_command with 20
        copy 1 into result
        finish function
    end if
    if key is equal-to 65307
        call do_command with 22
        copy 1 into result
        finish function
    end if
    if key is equal-to 65288
        call do_command with 4
        copy 1 into result
        finish function
    end if
    if state is not-equal-to 0
        if key is equal-to 122
            call do_command with 4
            copy 1 into result
            finish function
        end if
        if key is equal-to 110
            call do_command with 1
            copy 1 into result
            finish function
        end if
        if key is equal-to 113
            call do_command with 8
            copy 1 into result
            finish function
        end if
    end if
    copy 0 into result
finish function

begin function on_draw takes widget, cr, data
    if g_sheet is equal-to 1
        call draw_sheet with cr, widget
        copy 0 into result
        finish function
    end if
    call draw_table with cr, widget
    copy 0 into result
finish function

begin function on_quit
    call save_settings
    call gtk_main_quit
finish function

begin function menu_add takes menu, label, code keeping keep-4 as item
    call gtk_menu_item_new_with_label with label
    copy result into item
    call g_signal_connect_data with item, s_activate, address-of on_menu_item, code, 0, 0
    call gtk_menu_shell_append with menu, item
finish function

begin function menu_sep takes menu
    call gtk_separator_menu_item_new
    call gtk_menu_shell_append with menu, result
finish function

begin function menu_top takes bar, label keeping keep-3 as top, keep-4 as sub
    call gtk_menu_item_new_with_label with label
    copy result into top
    call gtk_menu_new
    copy result into sub
    call gtk_menu_item_set_submenu with top, sub
    call gtk_menu_shell_append with bar, top
    copy sub into result
finish function

; a radio item: first = 0 starts a new group, otherwise it joins the group of first
begin function menu_radio takes menu, label, code, first keeping keep-5 as item
    if first is equal-to 0
        call gtk_radio_menu_item_new_with_label with 0, label
    otherwise
        call gtk_radio_menu_item_new_with_label_from_widget with first, label
    end if
    copy result into item
    call g_signal_connect_data with item, s_toggled, address-of on_radio, code, 0, 0
    call gtk_menu_shell_append with menu, item
    copy item into result
finish function

begin function make_menus takes bar keeping keep-3 as menu, keep-4 as first, keep-5 as item
    call menu_top with bar, m_game
    copy result into menu
    call menu_add with menu, mi_new, 1
    call menu_add with menu, mi_restart, 2
    call menu_add with menu, mi_select, 3
    call menu_sep with menu
    call menu_add with menu, mi_undo, 4
    call menu_add with menu, mi_up, 5
    call menu_sep with menu
    call menu_add with menu, mi_quit, 8

    call menu_top with bar, m_games
    copy result into menu
    call menu_radio with menu, mi_g0, 30, 0
    copy result into first
    copy result into radio_game0
    call menu_radio with menu, mi_g1, 31, first
    copy result into radio_game1
    call menu_radio with menu, mi_g2, 32, first
    copy result into radio_game2

    call menu_top with bar, m_type
    copy result into menu
    call menu_radio with menu, mi_draw1, 6, 0
    copy result into first
    copy result into radio_draw1
    call menu_radio with menu, mi_draw2, 23, first
    copy result into radio_draw2
    call menu_radio with menu, mi_draw3, 7, first
    copy result into radio_draw3

    call menu_top with bar, m_view
    copy result into menu
    call menu_radio with menu, mi_2d, 10, 0
    copy result into first
    copy result into radio_view2
    call menu_radio with menu, mi_3d, 11, first
    copy result into radio_view3
    call menu_sep with menu
    call menu_add with menu, mi_tilt_more, 12
    call menu_add with menu, mi_tilt_less, 13
    call menu_sep with menu
    call menu_radio with menu, mi_theme0, 14, 0
    copy result into first
    copy result into radio_theme
    call menu_radio with menu, mi_theme1, 15, first
    call menu_radio with menu, mi_theme2, 16, first
    call menu_radio with menu, mi_theme3, 17, first

    call menu_top with bar, m_help
    copy result into menu
    call menu_add with menu, mi_rules, 20
    call menu_add with menu, mi_about, 21
finish function

begin function tool_button takes row, label, tip, code keeping keep-5 as button
    call gtk_button_new_with_label with label
    copy result into button
    call gtk_widget_set_tooltip_text with button, tip
    call g_signal_connect_data with button, s_clicked, address-of on_button, code, 0, 0
    call gtk_box_pack_start with row, button, 0, 0, 2
    call gtk_widget_set_can_focus with button, 0
finish function

begin function load_app_icon keeping keep-1 as slash
    call readlink with t_proc_exe, exe_dir, 4290
    if result is at-least 1
        copy exe_dir into scratch-1
        copy result into scratch-2
        copy 0 into 1 bytes at scratch-1 plus scratch-2 times 1
        call strrchr with exe_dir, 47
        copy result into slash
        if slash is not-equal-to 0
            copy 0 into 1 bytes at slash
        end if
    end if
    call snprintf with icon_buf, 4300, t_fmt_icon, exe_dir
    call gtk_window_set_default_icon_from_file with icon_buf, 0
finish function

begin function sync_menus
    if view_mode is equal-to 3
        call gtk_check_menu_item_set_active with radio_view3, 1
    otherwise
        call gtk_check_menu_item_set_active with radio_view2, 1
    end if
    if g_game is equal-to 0
        call gtk_check_menu_item_set_active with radio_game0, 1
        call gtk_menu_item_set_label with radio_draw1, lb_k1
        call gtk_menu_item_set_label with radio_draw2, lb_k2
        call gtk_menu_item_set_label with radio_draw3, lb_k3
    end if
    if g_game is equal-to 1
        call gtk_check_menu_item_set_active with radio_game1, 1
        call gtk_menu_item_set_label with radio_draw1, lb_f1
    end if
    if g_game is equal-to 2
        call gtk_check_menu_item_set_active with radio_game2, 1
        call gtk_menu_item_set_label with radio_draw1, lb_s1
        call gtk_menu_item_set_label with radio_draw2, lb_s2
        call gtk_menu_item_set_label with radio_draw3, lb_s3
    end if
    if g_game is equal-to 1
        call gtk_widget_set_visible with radio_draw2, 0
        call gtk_widget_set_visible with radio_draw3, 0
        call gtk_widget_set_sensitive with radio_draw1, 0
    otherwise
        call gtk_widget_set_visible with radio_draw2, 1
        call gtk_widget_set_visible with radio_draw3, 1
        call gtk_widget_set_sensitive with radio_draw1, 1
    end if
    if g_draw is equal-to 1
        call gtk_check_menu_item_set_active with radio_draw1, 1
    end if
    if g_draw is equal-to 2
        call gtk_check_menu_item_set_active with radio_draw2, 1
    end if
    if g_draw is equal-to 3
        call gtk_check_menu_item_set_active with radio_draw3, 1
    end if
finish function

share function main

begin function main takes arg_count, arg_list keeping keep-3 as column, keep-4 as bar, keep-5 as tools with locals row, status_row
    call g_set_prgname with app_name
    call g_set_application_name with app_title
    call gtk_init with 0, 0
    call draw_init
    call load_settings
    call load_app_icon
    call gtk_window_new with 0
    copy result into window
    call gtk_window_set_title with window, t_title
    call gtk_window_set_default_size with window, 1100, 800
    call g_signal_connect_data with window, s_destroy, address-of on_quit, 0, 0, 0
    call g_signal_connect_data with window, s_key, address-of on_key, 0, 0, 0
    call gtk_box_new with 1, 0
    copy result into column
    call gtk_container_add with window, column
    call gtk_menu_bar_new
    copy result into bar
    call gtk_box_pack_start with column, bar, 0, 0, 0
    call make_menus with bar
    call gtk_box_new with 0, 2
    copy result into tools
    call tool_button with tools, b_new, tip_new, 1
    call tool_button with tools, b_undo, tip_undo, 4
    call tool_button with tools, b_up, tip_up, 5
    call tool_button with tools, b_2d, tip_2d, 10
    call tool_button with tools, b_3d, tip_3d, 11
    call tool_button with tools, b_tilt_less, tip_tilt_less, 13
    call tool_button with tools, b_tilt_more, tip_tilt_more, 12
    call gtk_box_pack_start with column, tools, 0, 0, 2
    call gtk_drawing_area_new
    copy result into area
    call gtk_widget_set_size_request with area, 640, 480
    call gtk_widget_add_events with area, event_mask
    call g_signal_connect_data with area, s_draw, address-of on_draw, 0, 0, 0
    call g_signal_connect_data with area, s_press, address-of on_press, 0, 0, 0
    call gtk_box_pack_start with column, area, 1, 1, 0
    call gtk_box_new with 0, 24
    copy result into status_row
    call gtk_label_new with t_ready
    copy result into label_left
    call gtk_label_new with t_ready
    copy result into label_mid
    call gtk_label_new with t_ready
    copy result into label_right
    call gtk_label_set_xalign with label_left, 0.0
    call gtk_widget_set_hexpand with label_left, 1
    call gtk_widget_set_margin_start with label_left, 8
    call gtk_widget_set_margin_end with label_right, 8
    call gtk_box_pack_start with status_row, label_left, 1, 1, 0
    call gtk_box_pack_start with status_row, label_mid, 0, 0, 0
    call gtk_box_pack_start with status_row, label_right, 0, 0, 0
    call gtk_box_pack_start with column, status_row, 0, 0, 4
    call sync_menus
    copy 0 into loading
    call getenv with t_env_sheet
    if result is not-equal-to 0
        copy 1 into g_sheet
    end if
    call getenv with t_env_game
    if result is not-equal-to 0
        call atoi with result
        bit-and result with 4294967295
        if result is greater-than 0
            call start_game with result
        otherwise
            call new_random_game
        end if
    otherwise
        call new_random_game
    end if
    call getenv with t_env_demo
    if result is not-equal-to 0
        call demo_setup
    end if
    call g_timeout_add with 1000, address-of on_tick, 0
    call g_timeout_add with 25, address-of on_fly, 0
    call gtk_widget_show_all with window
    call gtk_main
    copy 0 into result
finish function
