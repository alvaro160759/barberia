<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        // Las ventas anuladas liberan su cita para permitir una nueva facturación
        // (sales.appointment_id es UNIQUE y CreateSale la valida).
        DB::table('sales')->where('status', 'CANCELLED')->whereNotNull('appointment_id')
            ->update(['appointment_id' => null]);
    }

    public function down(): void
    {
        // No reversible: el vínculo original queda en audit_logs.
    }
};
