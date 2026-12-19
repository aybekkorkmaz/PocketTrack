import 'package:flutter/material.dart';
import 'package:pocket_track/screens/add_transaction_screen.dart';
import 'package:pocket_track/screens/transactions_screen.dart';
import 'package:shared_preferences/shared_preferences.dart'; //verileri cihazın hafızasında saklar.
import 'dart:convert'; //JSON verisini String'e ve String'i JSON'a dönüştürür.

import 'islem.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "PocketTrack",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Color(0xFF101828)),
      ),
      home: const MyHomePage(title: "PocketTrack"),
    );
  }
}



class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});


  final String title;
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<Islem> islemler = [];
  double bakiye = 0.0;
  double toplamGelir =  0.0;
  double toplamHarcama =  0.0;
  double aylikButce = 10000.0;
  double baslangicBakiyesi =  0.0;
  double aylikHarcama = 0;

  void aylikHarcamayiHesapla() {
    aylikHarcama = 0;
    DateTime bugun = DateTime.now();

    for (var islem in islemler) {
      List<String> tarih = islem.tarih.split("/");

      // Aylık harcama hesaplama fonksiyonu yapay zekâ desteğiyle geliştirilmiştir.
      // İşlem tarihleri gün, ay ve yıl olarak ayrılarak mevcut ay ve yıla
      // ait harcamalar hesaplanır. Geçmiş ayların işlemleri korunur.


      if (tarih.length == 3 &&
          int.tryParse(tarih[1]) == bugun.month &&
          int.tryParse(tarih[2]) == bugun.year &&
          !islem.gelirSecili) {
        aylikHarcama += islem.tutar;
      }
    }
  }


  void islemSil(Islem islem){
    setState(() {
      islemler.remove(islem);//Islemi listeden kaldırır.
        if(islem.gelirSecili == true){
          toplamGelir -= islem.tutar;
          bakiye -= islem.tutar;
        }
      else{
        toplamHarcama -= islem.tutar;
        bakiye  += islem.tutar;
      }
    });
    islemleriKaydet(); //IslemSil sonrsı yapılan işlemleri kaydeder.
  }
  Future<void> islemleriKaydet() async {
    final depolama = await SharedPreferences.getInstance(); //SharedPreferences verileri kaydetmek ve okumak için.

    List<String> kayitliIslemler = islemler.map((islem) { //islemler.map işlem listesindeki elemanları tek tek dolaşarak dönüştürür.
      return jsonEncode(islem.toJson()); //jsonEncode işlem yapısını map yapısına çevirdi, islem.toJson map yapısını string'e çevirdi.
    }).toList(); //bu işlemleri listeye çeviriyoruz.

    await depolama.setStringList("islemler", kayitliIslemler);
    await depolama.setDouble("baslangicBakiyesi", baslangicBakiyesi);
    await depolama.setDouble("aylikButce",aylikButce);
    /*SetStringList string listesini cihazda sakladı.
    islemler verileri daha sonra bulabilmek için verdiğimiz isim.
    kayitliIslemler kayitli listemiz.
    await ile kayıt işleminin tamamlanmasını bekler.
     */
  }

    Future<void> islemleriYukle() async { //verileri yükleyen asenkron fonksiyon
      final depolama = await SharedPreferences.getInstance(); //Cihazdaki yerel depolama sistemine erişir.

      List<String>? kayitliIslemler = depolama.getStringList("islemler"); //String? değişkenin null olabileceğini belirtir.

      baslangicBakiyesi = depolama.getDouble("baslangicBakiyesi") ?? 0.0;
      aylikButce = depolama.getDouble("aylikButce") ?? 10000.0;

      //SharedPreferences içinde kayıt bulunmazsa ?? ile 12450-10000 varsayılan değerler olarak alınır.

      setState(() {
        if (kayitliIslemler != null) {
          islemler = kayitliIslemler.map((islem) {
            return Islem.fromJson(jsonDecode(islem));
          }).toList();
        }
        toplamGelir = 0;
        toplamHarcama = 0;
        bakiye = baslangicBakiyesi;

        for (var islem in islemler) {
          if (islem.gelirSecili) {
            toplamGelir += islem.tutar;
            bakiye += islem.tutar;
          } else {
            toplamHarcama += islem.tutar;
            bakiye -= islem.tutar;
          }
        }
      });
    }
  //jsonDecode(islem) string yapısını map yapısına çevirir.
//Islem.fromJson() map verisinden Islem nesnesini oluşturur.

  @override
  void initState(){
    super.initState();
    islemleriYukle();
  }

  void butceDuzenle() {
    TextEditingController butceController =
    TextEditingController(text: aylikButce.toString());

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Aylık Bütçeyi Düzenle"),
          content: TextField(
            controller: butceController,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: "Yeni Bütçe",
              prefixText: "\u20BA ",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("İptal"),
            ),
            ElevatedButton(
              onPressed: () async{
                double? yeniButce = double.tryParse( //girilen metin sayıya dönüştür.
                  butceController.text.replaceAll(',', '.'),
                  // Kullanıcının virgül veya nokta kullanarak ondalıklı sayı girebilmesini sağlamak için
                  // replaceAll(',', '.') dönüşümü yapay zekâ desteğiyle eklenmiştir.
                );
                if(yeniButce != null && yeniButce > 0){
                  setState(() {
                    aylikButce = yeniButce;
                  });
                  await islemleriKaydet();

                  if (!context.mounted) return;

                  // Flutter analyze sonucunda tespit edilen BuildContext kullanımıyla
                  // ilgili sorun yapay zekâ desteğiyle giderilmiştir.
                  // Asenkron işlem sonrasında context'in hâlâ geçerli olup olmadığı
                  // mounted kontrolü ile doğrulanmıştır.

                  Navigator.pop(context);
                }
              },
              child: Text("Kaydet"),
            ),
          ],
        );
      },
    );
  }

  void baslangicBakiyesiniDuzenle(){
    TextEditingController bakiyeController =
        TextEditingController
          (text: baslangicBakiyesi.toString());

    showDialog(
      context: context,
      builder: (context){
        return AlertDialog(
          title: Text("Başlangıç Bakiyesini Düzenle"),
          content: TextField(
            controller: bakiyeController,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: "Yeni Başlangıç Bakiyesi",
              prefixText: "\u20BA",
            ),
          ),
          actions: [
            TextButton(
              onPressed: (){
                Navigator.pop(context);
              },
              child: Text("İptal"),
            ),
            ElevatedButton(
              onPressed: () async{
                double? yeniBakiye = double.tryParse(//double parse ondalıklı sayıya çevirdi.
                  bakiyeController.text.replaceAll(",", "."), //virgülleri -> noktaya çevirdik.
                  //kullanıcıdan metin aldık.
                  //double? dönüşüm başarısız olursa değerin null olabileceğini belirtir.
                );
                if(yeniBakiye != null && yeniBakiye >= 0){
                  setState(() {
                    baslangicBakiyesi = yeniBakiye;
                    bakiye = baslangicBakiyesi;

                    toplamGelir = 0;
                    toplamHarcama = 0;
                    for(var islem in islemler){
                      if(islem.gelirSecili == true){ //işlemin gelir olduğunu anlarız.
                        toplamGelir += islem.tutar; //işlem tutarını gelire ekliyoruz. 2000tl eklersek toplam gelir 2000 artar
                        bakiye += islem.tutar; //işlem tutarını bakiyeye ekliyoruz. 2000tl eklersek bakiye 2000 artar
                      }
                      else{//işlenmin harcama olduğunu anlarız.
                        toplamHarcama += islem.tutar; //işlemin tutarını harcamalara ekliyoruz.
                        bakiye -= islem.tutar; //işlem tutarını bakiyeden çıkarıyoruz.
                      }
                    }
                  });
                  await islemleriKaydet();

                  if (!context.mounted) return;
                  // Flutter analyze sonucunda tespit edilen BuildContext kullanımıyla
                  // ilgili sorun yapay zekâ desteğiyle giderilmiştir.
                  // Asenkron işlem sonrasında context'in hâlâ geçerli olup olmadığı
                  // mounted kontrolü ile doğrulanmıştır.

                  Navigator.pop(context);
                }
              },
              child: Text("Kaydet"),
            )
          ],
        );
      },
    );
  }





  @override
  Widget build(BuildContext context) {
    aylikHarcamayiHesapla();
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        leading: Icon(Icons.signal_cellular_alt_rounded,color: Color(0xFF07852D),size: 30,),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 15.0),
            child: Icon(Icons.notifications_none,size: 30,),
          )
        ],
        backgroundColor: Color(0xFFF3F5F9),
        title: Text("PocketTrack",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 24),),
      ),
      floatingActionButton: SizedBox(height: 45,
        child: FloatingActionButton(
          shape: CircleBorder(),
          backgroundColor: Color(0xFF07852D),
          onPressed: ()async{
            Islem? sonuc = await Navigator.push(context, MaterialPageRoute(builder: (context) => AddTransactionScreen(bakiye)));

            if(sonuc != null){
              setState(() {
                bakiye = sonuc.bakiye;
                islemler.insert(0, sonuc); //Yapılan işlemleri listeye ekler.

                if(sonuc.gelirSecili == true){
                  toplamGelir += sonuc.tutar;
                }else{
                  toplamHarcama += sonuc.tutar;
                }
              });
              islemleriKaydet(); //her işlem yaptığımızda işlemlerimizi kaydeder.
            }

            //async: bir fonksiyonun asenkron olarak çalışmasını ve içerisinde await kullanılmasını sağlar.
            //await: Asenkron bir işlemin tamamlanmasını bekler, İşlem tamamlanmadan fonksiyonunun sonraki satırına geçilmez.

            //yani async = asenkron işlemler gerçekleştirmek için.
            //await: asenkron işleminin sonucunu beklemek için kullanılır.
          },
          child: Icon(Icons.add,color: Colors.white,),
        ),
      ),
      body:
        Column(
          children: [
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                image: DecorationImage(
                  fit: BoxFit.cover, //Arkaplanı daha da circular yapmak için
                  image: AssetImage("resimler/bakiyebg.png"),
                ),
                borderRadius: BorderRadius.circular(30),
              ),
              margin: EdgeInsets.all(15), //15 birim boşluk bıraktık.
              child: GestureDetector(
                onTap: baslangicBakiyesiniDuzenle,
                child: Row(
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      //bakiyebg.png yazı x ekseninde ortada, y ekseninde başta oldu.
                      crossAxisAlignment: .start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 15.0),
                          child: Text("Kalan Bakiye",style: TextStyle(color: Colors.white,fontSize: 20,),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 15.0),
                          child: Text("\u20BA${bakiye.toStringAsFixed(2)}",style: TextStyle(color: Colors.white,fontSize: 35,fontWeight: FontWeight.bold),),
                        ),
                      ],
                    ),


                    Padding(
                      padding: const EdgeInsets.only(right: 15.0),
                      child: Icon(Icons.account_balance_wallet,color: Colors.white,size: 50,),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11.0), //üstte ve altta gereksiz boşluk oluşmaz.
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(height: 80,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: Card(
                          color: Color(0xFFD6F1E1),
                          child:
                          Row(
                            children: [
                              Icon(Icons.arrow_upward,color: Color(0xFF07852D),size:30,),
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(left: 10.0,top: 7),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text("Gelir",style: TextStyle(fontSize: 15),),
                                      FittedBox(child: Text("\u20BA${toplamGelir.toStringAsFixed(2)}", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: SizedBox(height: 80,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: Card(
                          color: Color(0xFFF8E5EB),
                          child: Row(
                            children: [
                              Icon(Icons.arrow_downward,color: Color(0xFFC9233C),size: 30,),
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(left: 10.0,top: 7),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text("Harcama",style: TextStyle(fontSize: 15),),
                                      FittedBox(child: Text("\u20BA${toplamHarcama.toStringAsFixed(2)}", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
              SizedBox(height: 100,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 11.0), //üstte ve altta gereksiz boşluk oluşmaz.
                child: GestureDetector(
                  onTap: butceDuzenle,
                    child: Card(
                      child: Column(
                        children: [
                      Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 10,top: 10.0),
                            child: Icon(Icons.track_changes),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 10.0,top: 10.0),
                            child: Text("Aylık Bütçe",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 18.0),),
                          ),
                          Spacer(),
                          Padding(
                            padding: const EdgeInsets.only(right: 10.0),
                            child: Text("\u20BA${aylikHarcama.toStringAsFixed(2)} / \u20BA${aylikButce.toStringAsFixed(2)}",textAlign: TextAlign.right,),
                          ),
                        ],
                      ),
                      SizedBox(height: 50,
                        child: Row(
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(right: 20.0,left: 20.0),
                                child: SizedBox(height: 14,
                                  child: LinearProgressIndicator(
                                    value: aylikHarcama >= aylikButce ? 1.0 : aylikHarcama / aylikButce,
                                    //toplam harcamanın, aylık bütçeyi aşması durumunda LinearprogressIndicatorun %100 de durmasını yani taşmasını engelledik.
                                    minHeight: 10,
                                    color: aylikHarcama >= aylikButce ? Color(0xFFC9233C) : Color(0xFF007F57),
                                    //Bütçe dolmamışsa yeşil, dolmuş ve aşmışsa kırmızı renk olur bu sayede aylık bütçe hedefimizi
                                    //aşıp aşmadığımızı anlarız.
                                    backgroundColor: Colors.grey,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(right: 10.0),
                              child: Text("%${(aylikHarcama  / aylikButce * 100).toStringAsFixed(0)}",style: TextStyle(fontSize: 18,fontWeight: FontWeight.bold),),
                          ), //Bu kısımda aylık bütçe kısmını dinamik hale getirdik.
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
         ),
            Padding(
              padding: const EdgeInsets.only(right: 10.0),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0,top: 12.0),
                    child: Text("Son İşlemler",style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),
                  ),
                  Spacer(),
                  GestureDetector(
                      onTap: (){
                        setState(() {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => TransactionsScreen(islemler, islemSil)));
                        }); //Tümü yazısına bakınca transaction_screen geçiş yapılır.
                        //İşlemlerimizi transaction screene gönderdik TransactionsScreen(islemler).
                        //islemSil bilgisinide gönderdik.
                      },
                      child: Text("Tümü",style: TextStyle(color: Color(0xFF07852D),fontSize: 17.0),)),
                  Icon(Icons.arrow_forward,color: Color(0xFF07852D))
                ],
              ),
            ),


            Card(
              child: ListView.builder(
                shrinkWrap: true, //shrinkWrap: true özelliği, ListView yüksekliğinin içerisindeki elemanlara göre belirlenmesini sağlar.
                itemCount: islemler.length > 3 ? 3 : islemler.length,

                // Ana ekranda yalnızca son 3 işlemin gösterilmesini sağlayarak
                // işlem sayısı arttığında oluşabilecek Overflow hatasını önler.
                // Bu çözüm yapay zekâ desteğiyle geliştirilmiştir.


                itemBuilder: (context, indeks){
                  return ListTile(
                   leading: Icon(islemler[indeks].gelirSecili ? Icons.arrow_upward : Icons.arrow_downward,color: islemler[indeks].gelirSecili ? Color(0xFF07852D)
                       : Color(0xFFC9233C),),
                    title: Text(islemler[indeks].islemAdi,style: TextStyle(fontWeight: FontWeight.bold),),
                    subtitle: Text(islemler[indeks].tarih,style: TextStyle(fontSize: 12),),
                      trailing: Text("${islemler[indeks].gelirSecili ? "+" : "-"}${islemler[indeks].tutar.toStringAsFixed(2)}",style: TextStyle(
                          fontSize: 20,color: islemler[indeks].gelirSecili ? Color(0xFF07852D) : Color(0xFFC9233C),),),
                  );
                },
              ),
            ),
              Column(
                children: [
                  Row(
                    children: [
                    ],
                  ),
                ],
              ),

          ],
        ),
      bottomNavigationBar: BottomNavigationBar(
        onTap: (indeks) {
          if (indeks == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => TransactionsScreen(islemler, islemSil),
              ),
            );
          }
        },
        selectedItemColor: Color(0xFF07852D),
        unselectedItemColor: Colors.grey,
        unselectedLabelStyle: TextStyle(color: Colors.grey),
        showUnselectedLabels: true, //Seçili olmayan sekmeleri gösterir.
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Anasayfa",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.monetization_on_outlined),
            label: "İşlemler",
          ),
        ],
      ),
    );
  }
}

// FittedBox ve BoxFit.scaleDown kullanılarak büyük tutarların
// kartın genişliğini aşması engellenir.
// FittedBox ve BoxFit.scaleDown kısımları yapay zekâ desteğiyle geliştirilmiştir.

