<?php
namespace App\Application\Sales;
use App\Support\{Audit,Money,Records};
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
class UpdateSale {
    public function execute(array $d,int $id,int $branch,int $user): object {
        return DB::transaction(function()use($d,$id,$branch,$user){
            $s=DB::table('sales')->where('id',$id)->where('branch_id',$branch)->lockForUpdate()->first();abort_unless($s,404);
            if($s->status!=='CONFIRMED')Records::error('sale_id','Solo se pueden editar ventas confirmadas.');
            if(DB::table('sale_services as ss')->join('commission_settlement_items as i','i.sale_service_id','=','ss.id')->where('ss.sale_id',$id)->exists())Records::error('sale_id','La venta tiene comisiones liquidadas.');
            $services=$d['services']??[];$products=$d['products']??[];
            if(!$services&&!$products)Records::error('services','Agrega al menos un servicio o producto.');
            if($s->appointment_id){$appt=DB::table('appointments')->where('id',$s->appointment_id)->first();$d['customer_id']=$appt->customer_id;}
            elseif(!empty($d['customer_id']))Records::active('customers',(int)$d['customer_id']);
            $barbers=array_unique(array_column($services,'barber_id'));sort($barbers);
            DB::table('employees')->whereIn('id',$barbers)->orderBy('id')->lockForUpdate()->get();
            foreach($barbers as $b)Records::barber((int)$b,$branch,false,true);
            $paid=Money::cents((string)DB::table('payments')->where('sale_id',$id)->sum('amount'));
            $serviceRows=[];$productRows=[];$subtotal=0;$discounts=0;
            foreach($services as $line){
                $sv=DB::table('services')->where('id',$line['service_id'])->where('active',true)->first();
                if(!$sv)Records::error('services','Servicio no disponible.');
                $rate=DB::table('barber_service_rates')->where('branch_id',$branch)->where('employee_id',$line['barber_id'])->where('service_id',$line['service_id'])->where('active',true)->first();
                $qty=(int)$line['quantity'];$price=Money::cents((string)$sv->price);$discount=Money::cents((string)($line['discount_amount']??'0'));
                $net=$qty*$price-$discount;if($net<0)Records::error('discount_amount','El descuento supera el importe del servicio.');
                $barberPercent=(string)($rate?->barber_percentage??$sv->commission_percentage);$ownerPercent=(string)(100-$barberPercent);
                $barberAmount=Money::share($net,$barberPercent);$subtotal+=$qty*$price;$discounts+=$discount;
                $serviceRows[]=['branch_id'=>$branch,'service_id'=>$sv->id,'barber_id'=>$line['barber_id'],'service_name'=>$sv->name,'quantity'=>$qty,'unit_price'=>Money::decimal($price),'discount_amount'=>Money::decimal($discount),'net_amount'=>Money::decimal($net),'barber_percentage'=>$barberPercent,'owner_percentage'=>$ownerPercent,'barber_amount'=>Money::decimal($barberAmount),'owner_amount'=>Money::decimal($net-$barberAmount)];
            }
            usort($products,fn($a,$b)=>$a['product_id']<=>$b['product_id']);
            foreach($products as $line){
                $p=DB::table('branch_products')->where('branch_id',$branch)->where('product_id',$line['product_id'])->lockForUpdate()->first();
                $master=DB::table('products')->where('id',$line['product_id'])->where('active',true)->first();
                if(!$p||!$p->active||!$master||$master->usage_type==='INTERNAL')Records::error('products','Producto no disponible para venta.');
                $qty=(int)$line['quantity'];if(bccomp((string)$p->stock_qty,(string)$qty,3)<0)Records::error('products','Stock insuficiente para '.$master->name.'.');
                $price=Money::cents((string)$p->sale_price);$discount=Money::cents((string)($line['discount_amount']??'0'));$net=$qty*$price-$discount;
                if($net<0)Records::error('discount_amount','El descuento supera el importe del producto.');
                $subtotal+=$qty*$price;$discounts+=$discount;
                $productRows[]=['branch_id'=>$branch,'product_id'=>$p->product_id,'product_name'=>$master->name,'quantity'=>$qty,'unit_price'=>Money::decimal($price),'unit_cost'=>$p->average_cost,'discount_amount'=>Money::decimal($discount),'net_amount'=>Money::decimal($net)];
            }
            $total=$subtotal-$discounts;
            $hasPayments=isset($d['payments']);
            $payRows=[];$newPaid=0;
            if($hasPayments){
                foreach($d['payments'] as $p){
                    $method=Records::active('payment_methods',(int)$p['payment_method_id']);
                    $amt=Money::cents((string)$p['amount']);
                    if($amt<=0)Records::error('payments','Cada pago debe tener un monto mayor a cero.');
                    $newPaid+=$amt;$payRows[]=['payment_method_id'=>$method->id,'amount'=>Money::decimal($amt)];
                }
                if($newPaid>$total)Records::error('payments','La suma de pagos (S/'.Money::decimal($newPaid).') supera el total (S/'.Money::decimal($total).').' );
            }
            if(!$hasPayments&&$total<$paid)Records::error('total_amount','El nuevo total (S/'.Money::decimal($total).') no puede ser menor al monto ya cobrado (S/'.Money::decimal($paid).'). Anule la venta y registre una nueva.');
            // Reversa de productos vigentes: stock + movimiento RETURN, se marcan como anuladas.
            foreach(DB::table('sale_products')->where('sale_id',$id)->where('voided',false)->orderBy('product_id')->get() as $line){
                $p=DB::table('branch_products')->where('branch_id',$branch)->where('product_id',$line->product_id)->lockForUpdate()->first();
                DB::table('branch_products')->where('branch_id',$branch)->where('product_id',$line->product_id)->update(['stock_qty'=>bcadd((string)$p->stock_qty,(string)$line->quantity,3),'updated_at'=>now()]);
                Records::insert('inventory_movements',['branch_id'=>$branch,'product_id'=>$line->product_id,'type'=>'RETURN','quantity_delta'=>$line->quantity,'unit_cost'=>$line->unit_cost,'occurred_at'=>now(),'reason'=>'Edición venta '.$s->number,'created_by'=>$user,'operation_key'=>(string)Str::uuid()]);
            }
            DB::table('sale_products')->where('sale_id',$id)->where('voided',false)->update(['voided'=>true,'updated_at'=>now()]);
            // Líneas de servicio se reemplazan por completo (sin movimientos de inventario).
            DB::table('sale_services')->where('sale_id',$id)->delete();
            foreach($serviceRows as $row)Records::insert('sale_services',$row+['sale_id'=>$id]);
            foreach($productRows as $row){
                DB::table('branch_products')->where('branch_id',$branch)->where('product_id',$row['product_id'])->update(['stock_qty'=>bcsub((string)DB::table('branch_products')->where('branch_id',$branch)->where('product_id',$row['product_id'])->value('stock_qty'),(string)$row['quantity'],3),'updated_at'=>now()]);
                $lineId=Records::insert('sale_products',$row+['sale_id'=>$id,'voided'=>false]);
                Records::insert('inventory_movements',['branch_id'=>$branch,'product_id'=>$row['product_id'],'sale_product_id'=>$lineId,'type'=>'SALE','quantity_delta'=>-$row['quantity'],'unit_cost'=>$row['unit_cost'],'occurred_at'=>now(),'created_by'=>$user,'operation_key'=>(string)Str::uuid(),'request_hash'=>null]);
            }
            DB::table('sales')->where('id',$id)->update(['customer_id'=>$d['customer_id']??null,'subtotal_amount'=>Money::decimal($subtotal),'discount_amount'=>Money::decimal($discounts),'total_amount'=>Money::decimal($total),'notes'=>$d['notes']??null,'updated_at'=>now()]);
            if($hasPayments){
                $paidAt=DB::table('payments')->where('sale_id',$id)->min('paid_at')??now()->format('Y-m-d H:i:s');
                DB::table('payments')->where('sale_id',$id)->delete();
                foreach($payRows as $np){
                    Records::insert('payments',['sale_id'=>$id,'branch_id'=>$branch,'payment_method_id'=>$np['payment_method_id'],'cash_session_id'=>null,'amount'=>$np['amount'],'tip_amount'=>'0.00','reference'=>null,'paid_at'=>$paidAt,'created_by'=>$user,'operation_key'=>(string)Str::uuid(),'request_hash'=>null]);
                }
            }elseif(isset($d['payment_method_id'])){
                Records::active('payment_methods',(int)$d['payment_method_id']);
                DB::table('payments')->where('sale_id',$id)->update(['payment_method_id'=>(int)$d['payment_method_id'],'updated_at'=>now()]);
                // Ajustar pagos si el total cambió ($total ya está en centavos)
                $payments=DB::table('payments')->where('sale_id',$id)->orderBy('id')->get();
                $paymentSum=Money::cents((string)$payments->sum('amount'));
                $totalCents=(int)$total;
                if($payments->isNotEmpty()&&$paymentSum!==$totalCents){
                    $diff=$totalCents-$paymentSum;
                    $lastPayment=$payments->last();
                    $newAmount=Money::decimal(Money::cents((string)$lastPayment->amount)+$diff);
                    DB::table('payments')->where('id',$lastPayment->id)->update(['amount'=>$newAmount,'updated_at'=>now()]);
                }
            }
            Audit::log($branch,$user,'UPDATE','sales',$id,['old_total'=>(string)$s->total_amount,'new_total'=>Money::decimal($total)]);return DB::table('sales')->where('id',$id)->first();
        },3);
    }
}
