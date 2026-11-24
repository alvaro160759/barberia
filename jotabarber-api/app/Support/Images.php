<?php
namespace App\Support;
use Illuminate\Http\UploadedFile;
class Images {
    public const EXTS=['webp','png','jpg','jpeg'];
    public const MIMES=['image/jpeg','image/png','image/webp'];

    // Valida que el upload sea una imagen real sin depender de php_fileinfo.
    public static function isValidImage(UploadedFile $f): bool {
        $info=@getimagesize($f->getRealPath());
        return $info && in_array($info['mime'],self::MIMES);
    }

    // Guarda la imagen como {baseName}.webp (convierte con GD; si no está
    // disponible guarda el original). Borra versiones previas del mismo
    // baseName para no acumular archivos. Devuelve la ruta pública.
    public static function store(UploadedFile $f,string $publicDir,string $baseName): string {
        $dir=public_path($publicDir);
        if(!is_dir($dir))mkdir($dir,0755,true);
        foreach(glob($dir.'/'.$baseName.'.*')?:[] as $old)@unlink($old);
        $webp=$dir.'/'.$baseName.'.webp';
        if(self::toWebp($f->getRealPath(),$webp))return '/'.$publicDir.'/'.$baseName.'.webp';
        $ext=strtolower($f->getClientOriginalExtension());
        if(!in_array($ext,self::EXTS))$ext='webp';
        $name=$baseName.'.'.$ext;
        $f->move($dir,$name);
        return '/'.$publicDir.'/'.$name;
    }

    public static function delete(string $publicDir,string $baseName): void {
        foreach(glob(public_path($publicDir.'/'.$baseName.'.*'))?:[] as $f)@unlink($f);
    }

    private static function toWebp(string $srcPath,string $destPath): bool {
        if(!function_exists('imagewebp'))return false;
        $info=@getimagesize($srcPath);
        if(!$info)return false;
        $src=match($info['mime']){
            'image/jpeg'=>@imagecreatefromjpeg($srcPath),
            'image/png'=>@imagecreatefrompng($srcPath),
            'image/webp'=>@imagecreatefromwebp($srcPath),
            default=>false,
        };
        if(!$src)return false;
        imagepalettetotruecolor($src);
        imagesavealpha($src,true);
        $ok=@imagewebp($src,$destPath,88);
        imagedestroy($src);
        return (bool)$ok;
    }
}
