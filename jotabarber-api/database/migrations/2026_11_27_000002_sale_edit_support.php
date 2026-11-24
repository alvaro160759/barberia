<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (! Schema::hasColumn('sale_products', 'voided')) {
            DB::statement('ALTER TABLE sale_products ADD COLUMN voided BOOLEAN NOT NULL DEFAULT FALSE AFTER net_amount');
        }

        DB::table('permissions')->updateOrInsert(
            ['code' => 'sales.edit'],
            ['name' => 'Editar Ventas', 'module' => 'sales', 'created_at' => now(), 'updated_at' => now()]
        );
        $permissionId = DB::table('permissions')->where('code', 'sales.edit')->value('id');
        foreach (['admin', 'manager'] as $roleCode) {
            $roleId = DB::table('roles')->where('code', $roleCode)->value('id');
            if ($roleId && $permissionId) {
                DB::table('role_permissions')->updateOrInsert(
                    ['role_id' => $roleId, 'permission_id' => $permissionId],
                    ['role_id' => $roleId, 'permission_id' => $permissionId]
                );
            }
        }
    }

    public function down(): void
    {
        if (Schema::hasColumn('sale_products', 'voided')) {
            DB::statement('ALTER TABLE sale_products DROP COLUMN voided');
        }
        $permissionId = DB::table('permissions')->where('code', 'sales.edit')->value('id');
        if ($permissionId) {
            DB::table('role_permissions')->where('permission_id', $permissionId)->delete();
            DB::table('permissions')->where('id', $permissionId)->delete();
        }
    }
};
