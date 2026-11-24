<?php
namespace App\Http\Controllers;
use App\Support\{Api,Audit,Images};
use Illuminate\Http\Request;
class BrandController extends Controller {
    private const TYPES=['logo_full','logo_mini','login_bg'];
    private const DIR='uploads/brand';
    private const EXTS=Images::EXTS;

    public function show() {
        $out=[];
        foreach(self::TYPES as $t){
            $file=$this->findFile($t);
            $out[$t]=$file?asset(self::DIR.'/'.$file).'?v='.filemtime(public_path(self::DIR.'/'.$file)):null;
            $out[$t.'_custom']=$file!==null;
        }
        return Api::ok($out);
    }

    private function findFile(string $type): ?string {
        foreach(self::EXTS as $ext){
            $name=$type.'.'.$ext;
            if(is_file(public_path(self::DIR.'/'.$name)))return $name;
        }
        return null;
    }

    public function upload(Request $r) {
        $d=$r->validate([
            'type'=>'required|in:'.implode(',',self::TYPES),
            'image'=>'required|file|max:4096',
        ]);
        if(!Images::isValidImage($d['image']))
            return Api::error('El archivo no es una imagen válida (JPG, PNG o WebP).',422);
        Images::store($d['image'],self::DIR,$d['type']);
        Audit::log($this->branch($r),$this->user($r),'UPLOAD','brand_images',0,['type'=>$d['type']]);
        return $this->show();
    }

    public function destroy(Request $r,string $type) {
        abort_unless(in_array($type,self::TYPES),404);
        Images::delete(self::DIR,$type);
        Audit::log($this->branch($r),$this->user($r),'DELETE','brand_images',0,['type'=>$type]);
        return $this->show();
    }
}
