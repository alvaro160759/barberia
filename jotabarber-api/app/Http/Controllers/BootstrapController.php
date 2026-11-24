<?php
namespace App\Http\Controllers;
use App\Support\{Access,Api};
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
class BootstrapController extends Controller {
    // Devuelve en una sola llamada los catálogos que necesita la pantalla
    // de registro de servicios/POS, filtrados por los permisos del usuario.
    // Evita disparar 6-7 requests paralelos (cada uno paga el bootstrap de Laravel).
    public function pos(Request $r) {
        $branch=$this->branch($r);
        $perms=Access::permissions($this->user($r),$branch);
        $can=fn(string $p)=>$perms->contains($p);
        $out=['permissions'=>$perms->values()];

        $out['services']=$can('services.view')
            ?DB::table('services')->orderByDesc('id')->limit(500)->get()
            :[];

        if($can('products.view')){
            $anyPrice=DB::table('branch_products')->select('product_id')->selectRaw('MIN(sale_price) as price')->groupBy('product_id');
            $out['products']=DB::table('products')
                ->leftJoin('product_categories as pc','pc.id','=','products.category_id')
                ->leftJoin('branch_products as bp',function($j)use($branch){$j->on('bp.product_id','=','products.id')->where('bp.branch_id','=',$branch);})
                ->leftJoinSub($anyPrice,'ap','ap.product_id','=','products.id')
                ->select('products.*','pc.name as category_name',DB::raw('COALESCE(bp.sale_price,ap.price,0) as price'),'bp.average_cost as cost','bp.stock_qty as stock')
                ->orderByDesc('products.id')->limit(500)->get();
        } else $out['products']=[];

        // Directorio de empleados de la sucursal (datos mínimos, igual que /employees/directory)
        $out['employees']=DB::table('employees as e')
            ->whereExists(function($q)use($branch){$q->select(DB::raw(1))->from('employee_branches as eb')->whereColumn('eb.employee_id','=','e.id')->where('eb.branch_id',$branch)->where('eb.active',true);})
            ->select('e.id','e.first_name','e.last_name','e.job_type','e.active','e.avatar')
            ->orderBy('e.first_name')->limit(200)->get();

        $out['customers']=$can('customers.view')
            ?DB::table('customers')->orderByDesc('id')->limit(500)->get()
            :[];

        if($can('cash.view')){
            $out['payment_methods']=DB::table('payment_methods')->orderByDesc('id')->limit(100)->get();
            $out['cash_session']=DB::table('cash_sessions')->where('branch_id',$branch)->where('status','OPEN')->orderByDesc('id')->first();
        } else {$out['payment_methods']=[];$out['cash_session']=null;}

        $out['appointments']=$this->todayAppointments($r,$branch,$can('appointments.view'),$can('appointments.view_own'));

        return Api::ok($out);
    }

    private function todayAppointments(Request $r,int $branch,bool $canView,bool $canViewOwn): array {
        if(!$canView && !$canViewOwn)return [];
        $zone=DB::table('branches')->where('id',$branch)->value('timezone')??'UTC';
        $today=\Carbon\CarbonImmutable::now($zone)->toDateString();
        $q=DB::table('appointments as a')
            ->leftJoin('customers as c','c.id','=','a.customer_id')
            ->leftJoin('employees as e','e.id','=','a.barber_id')
            ->where('a.branch_id',$branch)
            ->whereIn('a.status',['PENDING','CONFIRMED'])
            ->where('a.starts_at','>=',\Carbon\CarbonImmutable::parse($today,$zone)->startOfDay()->utc())
            ->where('a.starts_at','<',\Carbon\CarbonImmutable::parse($today,$zone)->addDay()->startOfDay()->utc())
            ->select('a.*','c.first_name as customer_first_name','c.last_name as customer_last_name','c.phone as customer_phone','c.email as customer_email','e.first_name as barber_first_name','e.last_name as barber_last_name')
            ->orderBy('a.starts_at')->limit(200);
        if(!$canView && $canViewOwn){
            try{$q->where('a.barber_id',Access::barber($this->user($r),$branch));}
            catch(\Throwable){return [];}
        }
        return $q->get()->map(function($row)use($zone){
            $row->starts_local=\Carbon\CarbonImmutable::parse($row->starts_at,'UTC')->setTimezone($zone)->format('Y-m-d H:i');
            $row->ends_local=\Carbon\CarbonImmutable::parse($row->ends_at,'UTC')->setTimezone($zone)->format('H:i');
            return $row;
        })->all();
    }
}
