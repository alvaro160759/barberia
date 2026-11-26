<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        // Libera los horarios "eliminados" (active=0) que bloquean la UNIQUE
        // (branch_id, employee_id, weekday, starts_at) al re-crear el mismo turno.
        DB::table('barber_schedules')->where('active', false)->delete();
    }

    public function down(): void
    {
        // No reversible.
    }
};
