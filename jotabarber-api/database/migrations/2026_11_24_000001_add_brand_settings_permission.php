<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::table('permissions')->updateOrInsert(
            ['code' => 'settings.manage'],
            ['name' => 'Administrar Configuración', 'module' => 'settings', 'updated_at' => now(), 'created_at' => now()]
        );
        $permissionId = DB::table('permissions')->where('code', 'settings.manage')->value('id');
        $adminRoleId = DB::table('roles')->where('code', 'admin')->value('id');
        if ($permissionId && $adminRoleId) {
            DB::table('role_permissions')->updateOrInsert(
                ['role_id' => $adminRoleId, 'permission_id' => $permissionId]
            );
        }
        DB::table('menu_items')->updateOrInsert(
            ['code' => 'brand'],
            [
                'label' => 'Imagenes de marca',
                'route' => '/brand',
                'sort_order' => 85,
                'permission_id' => $permissionId,
                'active' => true,
                'updated_at' => now(),
                'created_at' => now(),
            ]
        );
    }

    public function down(): void
    {
        $permissionId = DB::table('permissions')->where('code', 'settings.manage')->value('id');
        DB::table('menu_items')->where('code', 'brand')->delete();
        if ($permissionId) {
            DB::table('role_permissions')->where('permission_id', $permissionId)->delete();
            DB::table('permissions')->where('id', $permissionId)->delete();
        }
    }
};
