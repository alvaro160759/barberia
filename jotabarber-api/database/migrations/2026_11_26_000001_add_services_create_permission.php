<?php
namespace Database\Migrations;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
return new class extends Migration {
    public function up(): void {
        $permissionId = DB::table('permissions')->where('code', 'services.create')->value('id');
        if (!$permissionId) {
            $permissionId = DB::table('permissions')->insertGetId([
                'code' => 'services.create',
                'name' => 'Crear Servicios',
                'module' => 'services',
                'created_at' => now(),
                'updated_at' => now(),
            ]);
        }
        // Admin ya tiene todos los permisos vía rol; receptionist puede crear pero no administrar.
        foreach (['admin', 'receptionist'] as $roleCode) {
            $roleId = DB::table('roles')->where('code', $roleCode)->value('id');
            if ($roleId) {
                DB::table('role_permissions')->updateOrInsert(
                    ['role_id' => $roleId, 'permission_id' => $permissionId]
                );
            }
        }
    }
    public function down(): void {
        $permissionId = DB::table('permissions')->where('code', 'services.create')->value('id');
        if ($permissionId) {
            DB::table('role_permissions')->where('permission_id', $permissionId)->delete();
            DB::table('permissions')->where('id', $permissionId)->delete();
        }
    }
};
