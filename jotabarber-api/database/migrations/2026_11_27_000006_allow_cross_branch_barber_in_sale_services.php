<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Quita el FK (barber_id, branch_id) -> employee_branches que exigía
        // que el barbero estuviera asignado a la sede de la venta.
        $fk = DB::selectOne(
            "SELECT CONSTRAINT_NAME FROM information_schema.KEY_COLUMN_USAGE
             WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sale_services'
               AND REFERENCED_TABLE_NAME = 'employee_branches' LIMIT 1"
        );
        if ($fk) {
            Schema::table('sale_services', function ($table) use ($fk) {
                $table->dropForeign($fk->CONSTRAINT_NAME);
            });
        }

        // Mantiene integridad mínima: barber_id debe existir en employees.
        $exists = DB::selectOne(
            "SELECT CONSTRAINT_NAME FROM information_schema.KEY_COLUMN_USAGE
             WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sale_services'
               AND COLUMN_NAME = 'barber_id' AND REFERENCED_TABLE_NAME = 'employees' LIMIT 1"
        );
        if (!$exists) {
            Schema::table('sale_services', function ($table) {
                $table->foreign('barber_id')->references('id')->on('employees');
            });
        }
    }

    public function down(): void
    {
        // No se revierte automáticamente: las ventas con barberos de otra
        // sede violarían el FK compuesto.
    }
};
