import 'package:flutter/material.dart';
import 'package:pocket_track/islem.dart';

class AddTransactionScreen extends StatefulWidget {
    final double bakiye;
  const AddTransactionScreen(this.bakiye, {super.key});
  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  bool gelirSecili = true; //true olduğu zaman gelir, false olduğu zaman harcama seçilir.
  late double bakiye;
  @override
  void initState(){ //Ekran oluşturulurken çalışır / yalnızca bir kere çalışır.
    super.initState();
    bakiye = widget.bakiye; //Anasayfadan gelen bakiyeyi kendi bakiyemize atar

    DateTime bugun = DateTime.now();
    tarihController.text = "${bugun.day}/${bugun.month}/${bugun.year}";
    // Bu bölüm yapay zekâ desteğiyle geliştirilmiştir.
   // İşlem ekleme ekranı açıldığında güncel tarih otomatik olarak
   // tarih alanına atanır. Kullanıcı isterse tarihi değiştirebilir.
  }


  @override
  void dispose(){
    tarihController.dispose(); //Tarih Controllerini temizle
    islemController.dispose(); //İşlem Controllerini temizle
    tutarController.dispose(); //Tutar Controllerini temizle
    super.dispose();
  }

  final TextEditingController tarihController = TextEditingController(); //Tarihi kontrol etmek için.
  final TextEditingController islemController = TextEditingController(); //Kullanıcının işlemini kontrol etmek için.
  final TextEditingController tutarController = TextEditingController(); //İşlemlerin ücretlerini kontrol etmek için.

  //TextEditingController yardımıyla kullanıcdan aldığımız verileri kontrol edebiliriz.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Color(0xFFF3F5F9),
        title: Text("İşlem Ekle",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 24),),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: SizedBox(height: 85,
                    child: GestureDetector(
                      onTap: (){
                        setState(() {
                          gelirSecili = true;
                        });
                      },
                      child: GestureDetector(
                        child: Card(
                          color: gelirSecili ? Color(0xFFD6F1E1) : Color(0xFFF3F3FA),
                          margin: EdgeInsets.all(15.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children:[
                              Padding(
                                padding: const EdgeInsets.only(right: 15.0),
                                child: Icon(Icons.payments_outlined,size: 35,),
                              ),
                              Text("Gelir",style: TextStyle(fontSize: 20),),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: SizedBox(height: 85,
                    child: GestureDetector(
                      onTap: (){
                        setState(() {
                          gelirSecili = false;
                        });
                      },
                      child: Card(
                        color: gelirSecili ? Color(0xFFF3F3FA) : Color(0xFFF8E5EB),
                        margin: EdgeInsets.all(15.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 15.0),
                              child: Icon(Icons.money_off_rounded,size: 35,),
                            ),
                            Text("Harcama",style: TextStyle(fontSize: 20),),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
           Container(
             height: 100,
             width: double.infinity,
             decoration: BoxDecoration(
               borderRadius: BorderRadius.circular(20),
               image: DecorationImage(
                 image: AssetImage("resimler/bakiyebg.png"),
                 fit: BoxFit.cover,
               ),
             ),
             margin: EdgeInsets.all(15), //15 birim boşluk bıraktık.
             child: Row(
               children: [
                 Padding(
                   padding: const EdgeInsets.only(left: 15.0),
                   child: Icon(Icons.account_balance_wallet,color: Colors.white,size: 50,),
                 ),
                 Column(
                   mainAxisAlignment: MainAxisAlignment.center,
                   crossAxisAlignment: .start,
                   children: [
                     Padding(
                       padding: const EdgeInsets.only(left: 15.0),
                       child: Text("Kalan Bakiye",style: TextStyle(color: Colors.white,fontSize: 20,),),
                     ),
                     Padding(
                       padding: const EdgeInsets.only(left: 15.0),
                       child: Text("\u20BA${bakiye.toStringAsFixed(2)}",style: TextStyle(color: Colors.white,fontSize: 35,fontWeight: FontWeight.bold),),
                       //toStringAsFixed(2) = virgülden sonraki basamak sayısını 2 olarak ayarlar.
                     ),
                   ],
                 ),
               ],
             ),
           ),
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Icon(Icons.toll_outlined),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 5.0),
                  child: Text(gelirSecili ? "Gelir Adı" : "Harcama Adı",style: TextStyle(fontSize: 20),),
                  //gelirsecili ? yaptık ki gelir - harcama seçildiğinde anlık olarak değişsin.
                ),
              ],
            ),
            SizedBox(height: 16,),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15.0),
              child: TextField(
                controller: islemController, //İşlemi kontrol etmek için.
                decoration: InputDecoration(
                  hintText: gelirSecili ? "Örn. Maaş, Burs, Ek Gelir" : "Örn. Market, Ulaşım, Yemek",
                  //Gelir ve Gider seçimine göre yazı değişecek.
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
            SizedBox(height: 25,),
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Icon(Icons.currency_lira),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 5.0),
                  child: Text("Tutar",style: TextStyle(fontSize: 20),),
                ),
              ],
            ),
            SizedBox(height: 16,),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15.0),
              child: TextField(
                controller: tutarController, //Tutarı kontrol etmek için.
                decoration: InputDecoration(
                    hintText: ("0,00"),
                    prefixIcon: Icon(Icons.currency_lira),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    )
                ),
                keyboardType: TextInputType.numberWithOptions(), //Sadece Sayı Girdisi
              ),
            ),
            SizedBox(height: 25),
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Icon(Icons.calendar_month),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 5.0),
                  child: Text("Tarih",style: TextStyle(fontSize: 20),),
                ),
              ],
            ),
            SizedBox(height: 16,),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15.0),
              child: TextField(
                controller: tarihController, //Tarihi Kontrol etmek amacıyla koyduk
                decoration: InputDecoration(
                    hintText: ("Tarih Seçiniz"),
                    prefixIcon: Icon(Icons.calendar_month), //Calendar Iconu solda olması için
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    )
                ),
                readOnly: true, //showDatePicker ekleneceği için klavyenin açılmasını engeller.
                onTap: () async{
                  DateTime? secilenTarih = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(), //Takvim açıldığında seçili olan tarih.
                      firstDate: DateTime(2000), //Seçilebilir en eski tarih.
                      lastDate: DateTime.now(), // seçilebilecek en ileri tarih.
                  );
                  if(secilenTarih != null){
                    tarihController.text = "${secilenTarih.day}/${secilenTarih.month}/${secilenTarih.year}";
                  }
                },
              ),
            ),
            SizedBox(height: 30,),
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(//Elevated B. stil
                      minimumSize: Size(double.infinity,55), //Double infinity butonun yatayda dolmasını sağlar
                        //55 ise minimum yükseliği ayarlar.
                      backgroundColor: gelirSecili ? Color(0xFF07852D) : Color(0xFFC9233C),
                      //Gelir-Harcama seçimine göre renk değişimi.
                      foregroundColor: Colors.white, //Yazı Rengi
                      shape: RoundedRectangleBorder( //Şekil
                        borderRadius: BorderRadius.circular(15.0), //Köşeleri Yuvarlaklaştır
                      )
                    ),
                    child: Text(gelirSecili ? "Gelir Ekle" : "Harcama Ekle",style: TextStyle(fontSize: 20),),
                    //Gelir-Harcama seçimine göre butonda yazının değişimini sağlar.
                    onPressed: (){
                      double? tutar = double.tryParse(
                        tutarController.text.replaceAll(",", "."),
                      );

                      if (tutar != null && tutar > 0) {
                        setState(() {
                          if (gelirSecili) {
                            bakiye += tutar;
                          } else {
                            bakiye -= tutar;

                            /* tutar != null yani kullanıcı geçerli bir sayı girdi mi?
                            tutar > 0 -> tutar 0 dan büyük mü?

                            bakiye += yani aslında (bakiye = bakiye + tutar) yani gelir.
                            bakiye -= aslında (bakiye = bakiye - tutar)

                            if(gelirSecili) true seçiliyse bakiye ekler -> bakiye = bakiye + tutar seçili olur.
                            if(gelirSecili) false seçilirse bakiyeden düşer -> bkaiye = bakiye - tutar seçilir.
                             */
                          }
                        });
                          Navigator.pop(context,Islem(bakiye, tutar, gelirSecili, islemController.text, tarihController.text)); //İşlem sırası sebebiyle buraya yazdık.
                        //key-value ilişkisi
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
