class Islem {
    double bakiye;
    double tutar;
    bool gelirSecili;
    String islemAdi;
    String tarih;
  Islem(this.bakiye, this.tutar, this.gelirSecili, this.islemAdi, this.tarih);

  //Verileri Kalıcı olarak saklayabilmek için SharedPreferences kullandık.

    Map<String, dynamic> toJson() => {
        "bakiye":bakiye,
        "tutar":tutar,
        "gelirSecili":gelirSecili,
        "islemAdi":islemAdi,
        "tarih":tarih,
    };
    factory Islem.fromJson(Map<String, dynamic> json){ //bir yukarıda işlemleri json'a çevirdik şimdi ise tam tersini yaptık.
        return Islem(
            json["bakiye"],
            json["tutar"],
            json["gelirSecili"],
            json["islemAdi"],
            json["tarih"],
        );
    }
}
