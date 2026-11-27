<?php
namespace App\Http\Controllers;
use App\Application\Sales\{CreateSale,UpdateSale,RegisterPayment,CancelSale};
use App\Support\{Access,Api,Money};
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
class SaleController extends Controller {
    public function index(Request $r) {
        $q=DB::table('sales as s')
            ->leftJoin('customers as c','c.id','=','s.customer_id')
            ->leftJoin('sale_services as ss','ss.sale_id','=','s.id')
            ->leftJoin('employees as e','e.id','=','ss.barber_id')
            ->select('s.id','s.number','s.sold_at','s.status','s.total_amount','s.subtotal_amount','s.discount_amount','s.customer_id','c.first_name as customer_first_name','c.last_name as customer_last_name','c.document_number as customer_document',DB::raw('MAX(e.first_name) as barber_first_name'),DB::raw('MAX(e.last_name) as barber_last_name'))
            ->selectSub(DB::table('sale_services')->whereColumn('sale_id','s.id')->selectRaw('COUNT(*)'),'services_count')
            ->selectSub(DB::table('sale_products')->whereColumn('sale_id','s.id')->where('voided',false)->selectRaw('COUNT(*)'),'products_count')
            ->groupBy('s.id','s.number','s.sold_at','s.status','s.total_amount','s.subtotal_amount','s.discount_amount','s.customer_id','c.first_name','c.last_name','c.document_number');
        if($r->filled('branch_id')){
            Access::require($this->user($r),$this->branch($r),'reports.global');
            $q->where('s.branch_id',(int)$r->input('branch_id'));
        }else{
            $q->where('s.branch_id',$this->branch($r));
        }
        if($r->filled('from'))$q->where('s.sold_at','>=',$r->input('from'));
        if($r->filled('to'))$q->where('s.sold_at','<=',$r->input('to').' 23:59:59');
        if($r->filled('status'))$q->where('s.status',$r->query('status'));
        $zone=DB::table('branches')->where('id',$this->branch($r))->value('timezone')??'UTC';
        $page=$q->orderByDesc('s.id')->paginate($this->perPage($r));
        $page->getCollection()->transform(function($row)use($zone){
            $local=\Carbon\CarbonImmutable::parse($row->sold_at,'UTC')->setTimezone($zone);
            $row->sold_at_local=$local->format('Y-m-d H:i');$row->sold_date=$local->toDateString();return $row;
        });
        return Api::ok($page);
    }
    public function paymentTotals(Request $r) {
        $q=DB::table('payments as p')
            ->join('sales as s','s.id','=','p.sale_id')
            ->join('payment_methods as m','m.id','=','p.payment_method_id')
            ->where('s.status','!=','CANCELLED');
        if($r->filled('branch_id')){
            Access::require($this->user($r),$this->branch($r),'reports.global');
            $q->where('s.branch_id',(int)$r->input('branch_id'));
        }else{$q->where('s.branch_id',$this->branch($r));}
        if($r->filled('from'))$q->where('p.paid_at','>=',$r->input('from'));
        if($r->filled('to'))$q->where('p.paid_at','<=',$r->input('to').' 23:59:59');
        $rows=$q->select('m.code',DB::raw('COALESCE(SUM(p.amount+p.tip_amount),0) as total'))->groupBy('m.code')->get();
        return Api::ok($rows->mapWithKeys(fn($x)=>[$x->code=>Money::decimal(Money::cents((string)$x->total))])->all());
    }
    public function show(Request $r) {
        $s=DB::table('sales')->where('id',$r->route('id'))->where('branch_id',$this->branch($r))->first();abort_unless($s,404);
        $zone=DB::table('branches')->where('id',$s->branch_id)->value('timezone')??'UTC';
        $s->sold_at_local=\Carbon\CarbonImmutable::parse($s->sold_at,'UTC')->setTimezone($zone)->format('Y-m-d H:i');
        $s->services=DB::table('sale_services as ss')->leftJoin('employees as e','e.id','=','ss.barber_id')->where('ss.sale_id',$s->id)->select('ss.*','e.first_name as barber_first_name','e.last_name as barber_last_name')->get();$s->products=DB::table('sale_products')->where('sale_id',$s->id)->where('voided',false)->get();$s->payments=DB::table('payments as p')->leftJoin('payment_methods as pm','pm.id','=','p.payment_method_id')->where('p.sale_id',$s->id)->select('p.*','pm.name as method_name','pm.code as method_code')->get();
        $s->barbers=$s->services->map(fn($x)=>['id'=>$x->barber_id,'name'=>trim(($x->barber_first_name??'').' '.($x->barber_last_name??''))])->filter(fn($x)=>$x['name']!=='')->unique('id')->values();
        $s->payments->transform(fn($p)=>tap($p,fn()=>$p->paid_at_local=\Carbon\CarbonImmutable::parse($p->paid_at,'UTC')->setTimezone($zone)->format('Y-m-d H:i')));
        $paid=$s->payments->reduce(fn($sum,$p)=>$sum+Money::cents((string)$p->amount),0);$s->paid_amount=Money::decimal($paid);$s->pending_amount=Money::decimal(Money::cents((string)$s->total_amount)-$paid);return Api::ok($s);
    }
    public function store(Request $r,CreateSale $action) {
        $d=$r->validate(['operation_key'=>'required|uuid','customer_id'=>'nullable|integer','appointment_id'=>'nullable|integer','notes'=>'nullable|string|max:2000','sold_at'=>'nullable|date','services'=>'sometimes|array|max:50','services.*.service_id'=>'required|integer','services.*.barber_id'=>'required|integer','services.*.quantity'=>'required|integer|min:1|max:100','services.*.discount_amount'=>'sometimes|regex:/^\d{1,8}(\.\d{1,2})?$/','products'=>'sometimes|array|max:50','products.*.product_id'=>'required|integer|distinct','products.*.quantity'=>'required|integer|min:1|max:10000','products.*.discount_amount'=>'sometimes|regex:/^\d{1,8}(\.\d{1,2})?$/']);
        return Api::ok($action->execute($d,$this->branch($r),$this->user($r)),'Venta registrada.',201);
    }
    public function update(Request $r,UpdateSale $action) {
        $d=$r->validate(['customer_id'=>'nullable|integer','notes'=>'nullable|string|max:2000','payment_method_id'=>'nullable|integer','payments'=>'sometimes|array|max:10','payments.*.payment_method_id'=>'required|integer','payments.*.amount'=>'required|regex:/^\d{1,8}(\.\d{1,2})?$/','services'=>'sometimes|array|max:50','services.*.service_id'=>'required|integer','services.*.barber_id'=>'required|integer','services.*.quantity'=>'required|integer|min:1|max:100','services.*.discount_amount'=>'sometimes|regex:/^\d{1,8}(\.\d{1,2})?$/','products'=>'sometimes|array|max:50','products.*.product_id'=>'required|integer|distinct','products.*.quantity'=>'required|integer|min:1|max:10000','products.*.discount_amount'=>'sometimes|regex:/^\d{1,8}(\.\d{1,2})?$/']);
        return Api::ok($action->execute($d,(int)$r->route('id'),$this->branch($r),$this->user($r)),'Venta actualizada.');
    }
    public function payment(Request $r,RegisterPayment $action) {
        $d=$r->validate(['operation_key'=>'required|uuid','payment_method_id'=>'required|integer','amount'=>'required|regex:/^\d{1,8}(\.\d{1,2})?$/','tip_amount'=>'sometimes|regex:/^\d{1,8}(\.\d{1,2})?$/','reference'=>'nullable|string|max:150','paid_at'=>'nullable|date']);
        return Api::ok($action->execute($d,(int)$r->route('id'),$this->branch($r),$this->user($r)),'Cobro registrado.',201);
    }
    public function cancel(Request $r,CancelSale $action) {$d=$r->validate(['reason'=>'required|string|max:255']);return Api::ok($action->execute((int)$r->route('id'),$d['reason'],$this->branch($r),$this->user($r)),'Venta anulada.');}
}
