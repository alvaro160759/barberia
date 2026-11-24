<?php
namespace App\Http\Middleware;
use App\Support\Access;
use Closure;
use Illuminate\Http\Request;
class RequirePermission {
    // Acepta "permiso" o "permisoA|permisoB" (basta con tener uno).
    public function handle(Request $r,Closure $next,string $permission) {
        $allowed=array_filter(explode('|',$permission));
        if(count($allowed)===1)Access::require($r->user()->id,$r->attributes->get('branch_id'),$allowed[0]);
        else Access::requireAny($r->user()->id,$r->attributes->get('branch_id'),$allowed);
        return $next($r);
    }
}
