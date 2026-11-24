<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        // Todas las citas duran 1 hora: duración por defecto y registros existentes.
        DB::statement('ALTER TABLE services MODIFY duration_minutes SMALLINT UNSIGNED NOT NULL DEFAULT 60');
        DB::table('services')->where('duration_minutes', '!=', 60)->update(['duration_minutes' => 60]);
    }

    public function down(): void
    {
        DB::statement('ALTER TABLE services MODIFY duration_minutes SMALLINT UNSIGNED NOT NULL DEFAULT 30');
    }
};
