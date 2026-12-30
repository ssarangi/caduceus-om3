/* ---- Metering on a button (feature/metering-button, 2026-12-30). A Button Function choice, "Metering" (code MT_CODE),
 * that opens the camera's own Metering choices (ESP, Ctr-Weighted, Spot, Spot Hi, Spot Sh) over the live view, as OK on
 * the control panel's Metering cell does. The dials and the arrows choose, a half-press goes back to shooting.
 *
 * CHANGES STOCK BEHAVIOUR only for a photo button set to Metering. OK and the control panel are left as they are.
 *
 * - The press and the release are pmbtn.s's (Picture Mode on a button): they do what OK's do on the shooting screen, so
 *   the camera application goes into its menu and every key works there as from the panel. pm_is answers PM_K_MT.
 * - The camera application then asks the GUI for the control panel (0x9715 / 0). pm_post leaves that as it is and sets
 *   mt_req. The shooting screen's handler does the panel's set-up and answers the GUI state MT_PANEL, and mt_gx (from
 *   gx_map, the state dispatcher's end) turns it into MT_STRIP with setting 1 as the item. That is what the panel's own
 *   OK handler 0x612556dc does (item at 0x61255720, its "can this be chosen now" question at 0x612558d5, the state at
 *   0x61255d2e; research/notes/2026-12-30-metering-on-a-button.md).
 * - If the camera says that Metering cannot be chosen now, the state stays MT_PANEL: the control panel opens.
 * - mt_req lives from that request to the GUI's next state change. Any other "open screen" request clears it.
 * - The menu: build.py dial_swap_menu puts MT_CODE before Night Mode in every photo Button Function list, with the
 *   camera's own name (string MT_NAME) and picture (MT_PIC), and our help line (mt_str). Not in the video buttons' lists.
 * - The debug log: "metering-button: presses=N opened=M refused=K". */
 .set MT_CODE, 3993               /* our function code (after Night Mode's 3992) */
 .set MT_ST0, 0x7d08              /* our string: the help line (after night.s 0x7d06 / 0x7d07) */
 .set MT_NAME, 169                /* the camera's string "Metering" (the panel's title for the cell) */
 .set MT_PIC, 392                 /* the camera's picture of ESP metering (the first in the Metering choices) */
 .set MT_PANEL, 0x0401            /* GUI state: the control panel, being prepared */
 .set MT_STRIP, 0x0407            /* GUI state: one setting's choices over the live view (ID_ST_MENU_FUNC_DIRECT) */
 .set MT_ITEM, 0x6037dfbc         /* u16: the setting that state shows */

.section .ext16,"ax"
/* mt_gx: `call mt_gx,[d2,d3,a2,a3],24` from gx_map (GUI task) while mt_req is set, d0 = the next GUI state (0 none)
 * -> d0 the state to go to. Uses d1, a0, a1, MDR. */
mt_gx:
 mov d0,d3
 mov d3,d1
 exthu d1
 cmp 0,d1
 beq 9f                           /* no state change yet */
 clr d2
 mov d2,(mt_req)
 cmp MT_PANEL,d1
 bne 9f
 mov SID_METERING,d0
 call MT_ID,[d2,d3,a2,a3],236     /* as the panel's OK: the setting's own id for the question */
 mov d0,d2
 call MT_SEL,[],4                 /* a0 = the object that knows what can be chosen now */
 mov (a0),a1
 mov (a1),a1
 exthu d2
 mov d2,d0
 calls (a1)
mt_ans:                            /* d0 = the answer (emu_test enters here) */
 cmp 1,d0
 bne 8f
 mov SID_METERING,d0
 movhu d0,(MT_ITEM)
 mov MT_STRIP,d3
 mov (mt_no),d0
 inc d0
 mov d0,(mt_no)
 bra 9f
8:
 mov (mt_nx),d0
 inc d0
 mov d0,(mt_nx)
9:
mt_end:
 mov d3,d0
 ret [d2,d3,a2,a3],24

mt_str:                            /* jmp from night.s ni_str (its frame, ret [d2],8; d0 the id): our help line, else on */
 cmp MT_ST0,d0
 beq 1f
 jmp pk_str
1:
 mov mt_t_help,a0
 ret [d2],8

/* mt_log: `call mt_log,[d2,d3,a2,a3],24` from the debug log's summary (uses d0, d1, a0, a1, MDR) */
mt_log:
 LGS mt_t1
 mov (mt_np),d0
 LGD
 LGS mt_t2
 mov (mt_no),d0
 LGD
 LGS mt_t3
 mov (mt_nx),d0
 LGD
 ret [d2,d3,a2,a3],24

 .balign 4
mt_req:
 .long 0                          /* 1 from our panel request to the GUI's next state change */
mt_np:
 .long 0                          /* presses turned into OK's */
mt_no:
 .long 0                          /* the Metering choices opened */
mt_nx:
 .long 0                          /* the camera refused: the panel opened */
mt_t1:
 .asciz "\r\nmetering-button: presses="
mt_t2:
 .asciz " opened="
mt_t3:
 .asciz " refused="
 .balign 2
mt_t_help:                         /* "Opens the Metering choices / from the shooting screen." (UTF-16; CR LF between) */
 .short 79, 112, 101, 110, 115, 32, 116, 104, 101, 32, 77, 101, 116, 101, 114, 105, 110, 103, 32, 99
 .short 104, 111, 105, 99, 101, 115, 13, 10, 102, 114, 111, 109, 32, 116, 104, 101, 32, 115, 104, 111
 .short 111, 116, 105, 110, 103, 32, 115, 99, 114, 101, 101, 110, 46, 0
 .balign 4
