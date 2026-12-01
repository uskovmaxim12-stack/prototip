// =====================================================================
// Корпус датчика присутствия: Arduino UNO + радар LD2420 + 3 светодиода
// Все размеры в мм. Проверяйте посадочные размеры по своим компонентам.
//
// РЕЖИМЫ:
//   part = "base"      — основание, готовое к экспорту в STL
//   part = "lid"       — крышка в ориентации для печати (бортик на столе)
//   part = "test"      — тестовая планка отверстий светодиодов
//   part = "all"       — все детали разложены отдельно для печати
//   part = "assembled" — визуальная сборка для проверки геометрии
//
// Для Cura: автоматическая сборка presence_sensor_case.stl выполняется GitHub Actions.
// Режим all не экспортируйте одним STL, если детали должны печататься отдельно.
// =====================================================================

part = "all"; // "all", "base", "lid", "test", "assembled"

$fn = 64;

// ---------------- Светодиоды ----------------
led_hole_d     = 5.2; // Подбирается тестовой планкой
cb_d           = 6.3; // Выемка под ободок светодиода изнутри
cb_depth       = 1.0;
led_pitch      = 10;
led_from_right = 16;
led_zc         = 16;

// ---------------- Arduino UNO ----------------
board_w = 68.6;
board_d = 53.4;
holes = [[14.0, 2.5], [15.3, 50.7], [66.1, 7.6], [66.1, 35.5]];
pad        = 3.0;
standoff_d = 7;
standoff_h = 5;
pin_d      = 3.0;
pin_h      = 2.4;

// ---------------- Корпус ----------------
wall     = 2.4;
floor_t  = 2.4;
total_h  = 34;
lid_t    = 2.4;
corner_r = 4;
lid_clr  = 0.30; // Радиальный зазор между бортиком крышки и корпусом
lip_h    = 3.5;
lip_t    = 1.6;

// ---------------- Окно радара ----------------
win_w = 26;
win_h = 26;
win_x = 6;
win_z = 4;
skin  = 1.2; // Толщина пластика перед радаром; проверьте работу LD2420

// ---------------- Вырезы разъёмов на левой стенке ----------------
cut_power_jack = true;
usb_y  = 31;
usb_w  = 14;
jack_y = 3;
jack_w = 13;
conn_h = 12.5;

// ---------------- Расчётные размеры ----------------
W = board_w + 2*pad + 2*wall;
D = board_d + 2*pad + 2*wall;
base_h   = total_h - lid_t;
board_x0 = wall + pad;
board_y0 = wall + pad;
board_z  = floor_t + standoff_h;
conn_z   = board_z + 1.2;
led_x    = W - led_from_right;
Rin      = max(corner_r - wall, 0.3);

module rrect(w, d, h, r) {
    linear_extrude(height = h)
        hull()
            for (x = [r, w-r])
                for (y = [r, d-r])
                    translate([x, y]) circle(r = r);
}

// Основание корпуса. Верх открыт под съёмную крышку.
module base() {
    difference() {
        union() {
            difference() {
                rrect(W, D, base_h, corner_r);
                translate([wall, wall, floor_t])
                    rrect(W-2*wall, D-2*wall, base_h, Rin);
            }

            // Стойки и центрирующие штырьки под отверстия платы.
            for (h = holes)
                translate([board_x0+h[0], board_y0+h[1], floor_t-0.01]) {
                    cylinder(d=standoff_d, h=standoff_h+0.01);
                    translate([0, 0, standoff_h])
                        cylinder(d=pin_d, h=pin_h);
                }
        }

        // Три горизонтальных отверстия под светодиоды.
        for (i = [-1:1])
            translate([led_x, 0, led_zc+i*led_pitch]) {
                rotate([-90, 0, 0])
                    translate([0, 0, -0.1])
                        cylinder(d=led_hole_d, h=wall+0.2);
                // Углубление под ободок со стороны внутренней полости.
                translate([0, wall-cb_depth, 0])
                    rotate([-90, 0, 0])
                        cylinder(d=cb_d, h=cb_depth+0.1);
            }

        // Внутреннее углубление под радар; снаружи остаётся стенка skin.
        translate([win_x, skin, win_z])
            cube([win_w, wall-skin+0.01, win_h]);

        // Вырезы USB и питания.
        translate([-0.1, board_y0+usb_y, conn_z])
            cube([wall+0.2, usb_w, conn_h]);

        if (cut_power_jack)
            translate([-0.1, board_y0+jack_y, conn_z])
                cube([wall+0.2, jack_w, conn_h]);
    }
}

// Геометрия крышки в положении сборки:
// пластина находится сверху, а бортик направлен ВНИЗ внутрь корпуса.
module lid_geometry() {
    lw = W-2*wall-2*lid_clr;
    ld = D-2*wall-2*lid_clr;
    lr = max(Rin-lid_clr, 0.4);

    union() {
        rrect(W, D, lid_t, corner_r);
        translate([wall+lid_clr, wall+lid_clr, -lip_h])
            difference() {
                rrect(lw, ld, lip_h+0.01, lr);
                translate([lip_t, lip_t, -0.1])
                    rrect(lw-2*lip_t, ld-2*lip_t, lip_h+0.3,
                          max(lr-lip_t, 0.3));
            }
    }
}

// Для печати крышка автоматически ориентирована бортиком на стол.
// Пластина крышки располагается над бортиком.
module lid_print() {
    translate([0, 0, lip_h])
        lid_geometry();
}

// Тестовая планка: отверстия 5.0 / 5.1 / 5.2 / 5.3 / 5.4 мм.
module test_strip() {
    difference() {
        union() {
            cube([50, wall, 14]);
            cube([50, 10, 1.2]);
        }
        for (i = [0:4])
            translate([5+i*10, -0.1, 8])
                rotate([-90, 0, 0])
                    cylinder(d=5.0+0.1*i, h=wall+0.2);
    }
}

// Сборочный просмотр: крышка расположена над открытым основанием.
module assembled() {
    base();
    translate([0, 0, base_h])
        lid_geometry();
}

// Раскладка отдельных деталей. Каждая деталь остаётся отдельным телом.
module print_layout() {
    base();
    translate([W+8, 0, 0]) lid_print();
    translate([0, D+8, 0]) test_strip();
}

if (part == "base") {
    base();
} else if (part == "lid") {
    lid_print();
} else if (part == "test") {
    test_strip();
} else if (part == "assembled") {
    assembled();
} else {
    print_layout();
}
