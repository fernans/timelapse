package  {
	import flash.display3D.IndexBuffer3D;
	
	public class CriptoLib {

		public function CriptoLib() {
			// constructor code
		}
		
		// genera una clave (hex) aleatoria de l digitos
		public function generateRandomKey(l:uint):String {
			var r:String="";
			for (var i:uint=0;i<l;i++) r+=(decToHex(Math.random()*16));
			return r.toUpperCase();
		}
		
		public function format(r:String,finput:Array=null):String {
			r=unformat(r); // asegurarse de que no lleva ya guiones
			var f:Array=new Array();
			if (finput!=null) f=f.concat(finput); else f=[8,4,4,4,16];//f=[4,4,4,4];
			var resultado:String="";
			var i:int=0; var l:int=1;
			while (f.length>0 && r.length>i) {
				l=int(f.shift());
				resultado+=r.substr(i,l);
				i+=l;
				if (f.length>0 && r.length>i) resultado+="-";
			}
			return resultado.toUpperCase();
		}
		public function unformat(r:String):String {
			var a:Array=r.split("-"); // bloques que estan separados por -
			var rr:String = a.join(""); // juntarlos, sin espacion ni nada entre medias
			return rr.toUpperCase();
		}
		
		// encripta la cadena str(hex) con la clave key(hex)
		public function encryptString(str:String, key:String):String {
			str = addPadding(str, 8);
			var formattedKey:Vector.<uint> = formatKey(key);
			var dataBytes:Vector.<uint> = fromHex(str);
			var temp:Vector.<uint>;
	
			var cipher:String = "";
			var tempData:Vector.<uint> = new Vector.<uint>();
			for(var i:uint=0; i < dataBytes.length; i+=2)
			{
				tempData[0] = dataBytes[i];
				tempData[1] = dataBytes[i+1];
				cipher += toHex(encipher(tempData, formattedKey));
			}
			return cipher;
		};
		
		// desencripta el cifrado cipher(hex) con la clave key(hex);
		public function decryptString(cipher:String, key:String):String {
			var formattedKey:Vector.<uint> = formatKey(key);
			var dataBytes:Vector.<uint> = fromHex(cipher);
			
			var plain:String = "";
			var tempData:Vector.<uint> = new Vector.<uint>();
			for(var i:uint=0; i < dataBytes.length; i+=2)
			{
				tempData[0] = dataBytes[i];
				tempData[1] = dataBytes[i+1];
				plain += toHex(decipher(tempData, formattedKey));
			}
			return plain;
		};

		// PRIVATE METHODS

		private function encipher(v:Vector.<uint>, k:Vector.<uint>):Vector.<uint> {
			var loops:uint=32;
			var v0:uint=v[0];
			var v1:uint=v[1];
			var sum:uint=0;
			var delta:uint=0x9E3779B9;
			var k0:uint=k[0], k1:uint=k[1], k2:uint=k[2], k3:uint=k[3];
			var temp:uint;
			for(var i:uint=0; i<loops; i++) {
					  sum += delta;
					  v0 += uint(uint((v1<<4) + k0) ^ uint(v1 + sum) ^ uint((v1>>>5) + k1));
					  v0=v0%16;
					  v1 += uint(uint((v0<<4) + k2) ^ uint(v0 + sum) ^ uint((v0>>>5) + k3));  	
					  v1=v1%16;
			}
			v[0]=v0;
			v[1]=v1;
			return v;
		};
	
		private function decipher(v:Vector.<uint>,k:Vector.<uint>):Vector.<uint> {
			var loops:uint=32;
			var v0:uint=v[0];
			var v1:uint=v[1];
			var delta:Number=0x9E3779B9;
			var sum:Number=delta*loops;
			var k0:uint=k[0], k1:uint=k[1], k2:uint=k[2], k3:uint=k[3];
			for(var i:uint=0; i<loops; i++) {
				v1 -= uint((uint(v0<<4) + k2) ^ uint(v0 + sum) ^ uint((v0>>>5) + k3));
				v1=v1%16;
				v0 -= uint((uint(v1<<4) + k0) ^ uint(v1 + sum) ^ uint((v1>>>5) + k1));
				v0=v0%16;
				sum -= delta;                                
			}
			v[0]=v0;
			v[1]=v1;
			return v;
		};	
		
		// convierte de String (hex) a Vector<int>
		private function fromHex(s:String):Vector.<uint> {
			var r:Vector.<uint>=new Vector.<uint>();
			while(s.length>0) {
				r.push(hexToDec(s.substr(0,1)));
				s=s.substr(1); // eliminando el primero
			}
			return r;
		}
		// convierte de Vector<int> a String (hex)
		private function toHex(r:Vector.<uint>):String {
			var s:String="";
			while(r.length>0) s+=decToHex(r.shift());
			return s;
		}
		
		private var str_hex:String="0123456789ABCDEF";
		private function hexToDec(i:String):uint {
			i=i.toUpperCase();
			return str_hex.indexOf(i);
		}
		private function decToHex(i:uint):String {
			i=i%16; // asegurar de 0-15
			return str_hex.charAt(i);
		}
		
		private function addPadding(input:String, m:uint):String {
			// añade '0's al final, hasta que la longitud sea multiplo de m
			var toAdd:uint=(8-(input.length%m))%8;
			for (;toAdd>0;toAdd--) input+="0";
			return input;
		}
		
		private function formatKey(key:String):Vector.<uint> {
			// convierte 
        	var formattedKey:Vector.<uint>=fromHex(key);
			if (formattedKey.length > 4*16) {
				trace("Key cannot be greater than 128-bit in length!");
			}
			else if (formattedKey.length < 4) {
				for (var i = formattedKey.length; i < 4; i++) {
					formattedKey[i] = 0;
				}
			}
			return formattedKey;
		};

	}
	
}
