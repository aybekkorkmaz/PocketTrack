import 'package:flutter/material.dart';
import 'package:pocket_track/islem.dart';

class TransactionsScreen extends StatefulWidget {
  final List<Islem> islemler;
  final Function(Islem) onIslemSil; //Bir ekrandan diğerine fonksiyon gönderebiliyoruz.
  
  const TransactionsScreen(this.islemler, this.onIslemSil, {super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String seciliFiltre = "Tümü"; //Kullanıcının hangi filtreyi seçtiğini tutar.
  @override
  Widget build(BuildContext context) {

    List<Islem> filtelenmemisIslem = [];

    for(var islem in widget.islemler){
      if(seciliFiltre == "Tümü"){ //Tümünü filtreler
        filtelenmemisIslem.add(islem);
      }
      else if(seciliFiltre == "Gelir" && islem.gelirSecili == true){ //"Gelir" secili ve islem gelir seçiliyse
        filtelenmemisIslem.add(islem);
      }
      else if(seciliFiltre == "Harcama" && islem.gelirSecili == false){ //"Harcama" seçili ve işlem gelir seçili değilse
        filtelenmemisIslem.add(islem);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("İşlemler"),
      ),
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
             TextButton(
               onPressed: (){
                 setState(() {
                   seciliFiltre = "Tümü"; //Kullancı Tümü filtresini seçer
                 });
               },
               child: Text("Tümü",style: TextStyle(color: seciliFiltre == "Tümü" ? Color(0xFF07852D) : Colors.grey),),
             ),
              TextButton(
                onPressed: (){
                  setState(() {
                    seciliFiltre = "Gelir"; //Kullancı Tümü filtresini seçer
                  });
                },
                child: Text("Gelir",style: TextStyle(color: seciliFiltre == "Gelir" ? Color(0xFF07852D) : Colors.grey),),
              ),
              TextButton(
                onPressed: (){
                  setState(() {
                    seciliFiltre = "Harcama"; //Kullancı Tümü filtresini seçer
                  });
                },
                child: Text("Harcama",style: TextStyle(color: seciliFiltre == "Harcama" ? Color(0xFF07852D) : Colors.grey),),
              ),

            ],
        ),
        Expanded(
          child: ListView.builder(
            itemCount: filtelenmemisIslem.length,
            itemBuilder: (context,indeks){
              return Dismissible(
                key: ObjectKey(filtelenmemisIslem[indeks]),
                background: Container(
                  color: Color(0xFFC9233C),
                  alignment: Alignment.centerRight,
                  child: Padding( //padding ile ikonun konumunu biraz daha sola aldık ki ekranın kenarında kalmasın.
                    padding: const EdgeInsets.only(right: 20.0),
                    child: Icon(Icons.delete,color: Colors.white,),
                  ),
                ),
                direction: DismissDirection.endToStart,
                onDismissed: (direction){
                  setState(() {
                    widget.onIslemSil(filtelenmemisIslem[indeks]);
                  });
                },
                  child:  ListTile(
              leading: Icon(
              filtelenmemisIslem[indeks].gelirSecili ? Icons.arrow_upward : Icons.arrow_downward, //dinamik ikon ekledik gelir seçili ve harcama için ayrı için ayrı ikonlar
              color: filtelenmemisIslem[indeks].gelirSecili ? Color(0xFF07852D) : Color (0xFFC9233C), //dinamik renk değişimi icon renkleri için.
              ),
              title: Text(filtelenmemisIslem[indeks].islemAdi,style: TextStyle(fontWeight: FontWeight.bold),),
              subtitle: Text(filtelenmemisIslem[indeks].tarih,),
              trailing: Text("${filtelenmemisIslem[indeks].gelirSecili ? "+" : "-" }\u20BA${filtelenmemisIslem[indeks].tutar.toStringAsFixed(2)}",style: TextStyle(fontSize: 20,
              color: filtelenmemisIslem[indeks].gelirSecili ? Color (0xFF07852D) : Color(0xFFC9233C),),),
              //burada yapılan işlemin gelir-gider durumuna göre başındaki işareti, rengini, text boyutunu ayarladık.
                  ),
                );
              },
            ),
          ),
        ]
      ),
    );
  }
}

//Neden filtelenmemisIslem kullandık: zaten filtelenmemisIslem başta boş bir listeydi. biz bu listeye
//harcama-gelir adını, tarihi ve harcama-gelir miktarını bu liste içerisine kaydettik.
//onDismissed kullanıcı bir işlemi kaydırıp ekrandan kaldırdığında çalışır. (kullanıcı kaydırmadan çalışmaz)
//direction: hangi yöne kaydırıldığı
//onIslemSil: işlem silme işleminde kullandığımız fonksiyon, silinecek işlemi belirliyoruz.