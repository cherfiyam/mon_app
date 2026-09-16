import 'package:flutter/material.dart';


class OperateurDynamicChecklistPage extends StatefulWidget {

  final String title;
  final String atelier;
  final String ligne;
  final List<String> elements;


  const OperateurDynamicChecklistPage({

    super.key,

    required this.title,

    required this.atelier,

    required this.ligne,

    required this.elements,

  });



  @override
  State<OperateurDynamicChecklistPage> createState() =>
      _OperateurDynamicChecklistPageState();

}




class _OperateurDynamicChecklistPageState
    extends State<OperateurDynamicChecklistPage> {



  final TextEditingController commentaireController =
      TextEditingController();



  final Map<String,String> etats = {};



  int get total => widget.elements.length;



  int get controles =>
      etats.values
          .where((e)=> e != "Non contrôlé")
          .length;



  int get progression {

    if(total == 0) return 0;

    return ((controles / total)*100).round();

  }





  void afficherInfo(String element){


    showDialog(

      context: context,

      builder: (context){


        return AlertDialog(

          title: const Text(
            "Informations",
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),


          content: Column(

            mainAxisSize: MainAxisSize.min,

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [


              Text(
                "Contrôle : $element",
              ),


              const SizedBox(height:15),


              const Text(
                "Description :\nContrôle obligatoire opérateur.",
              ),


              const SizedBox(height:15),


              const Text(
                "Méthode :\nContrôle visuel",
              ),


              const SizedBox(height:15),


              const Text(
                "Référence :\nInstruction travail Yamaha",
              ),


            ],

          ),



          actions: [

            TextButton(

              onPressed: (){

                Navigator.pop(context);

              },

              child: const Text("Fermer"),

            )

          ],


        );


      },

    );


  }






  Widget controlCard(String element){


    String etat = etats[element] ?? "Non contrôlé";



    return Container(


      margin: const EdgeInsets.symmetric(
        vertical: 8,
      ),


      padding: const EdgeInsets.all(16),


      decoration: BoxDecoration(


        color: Colors.white,


        borderRadius: BorderRadius.circular(18),


        border: Border.all(
          color: Colors.red,
          width:2,
        ),


      ),




      child: Column(

        children: [


          Row(

            children: [


              Expanded(

                child: Text(

                  element,

                  style: const TextStyle(

                    fontSize:18,

                    fontWeight: FontWeight.bold,

                  ),

                ),

              ),



              IconButton(

                onPressed: (){

                  afficherInfo(element);

                },


                icon: const Icon(
                  Icons.more_vert,
                ),

              )

            ],

          ),



          Row(

            children: [


              Icon(

                etat=="Conforme"

                ? Icons.check_circle

                : etat=="Anomalie"

                ? Icons.warning

                : Icons.circle,


                color:

                etat=="Conforme"

                ? Colors.green

                : etat=="Anomalie"

                ? Colors.red

                : Colors.grey,

              ),



              const SizedBox(width:8),



              Text(

                etat,

                style: TextStyle(

                  fontWeight: FontWeight.bold,

                  color:

                  etat=="Conforme"

                  ? Colors.green

                  : etat=="Anomalie"

                  ? Colors.red

                  : Colors.grey,

                ),

              )

            ],

          ),




          const SizedBox(height:12),




          Row(

            children: [


              Expanded(

                child: ElevatedButton(

                  onPressed: (){


                    setState((){

                      etats[element]="Conforme";

                    });


                  },


                  style: ElevatedButton.styleFrom(

                    backgroundColor: Colors.green,

                    foregroundColor: Colors.white,

                  ),


                  child: const Text("OK"),

                ),

              ),




              const SizedBox(width:10),




              Expanded(

                child: ElevatedButton(

                  onPressed: (){


                    setState((){

                      etats[element]="Anomalie";

                    });


                  },


                  style: ElevatedButton.styleFrom(

                    backgroundColor: Colors.red,

                    foregroundColor: Colors.white,

                  ),


                  child: const Text("Pas OK"),

                ),

              )


            ],

          )


        ],


      ),


    );


  }








  void enregistrer(){


    ScaffoldMessenger.of(context).showSnackBar(

      const SnackBar(

        content: Text(
          "Checklist enregistrée",
        ),

        backgroundColor: Colors.green,

      ),

    );


  }






  @override
  Widget build(BuildContext context) {


    return Scaffold(


      backgroundColor: const Color(0xFFF4F6F8),



      appBar: AppBar(

        title: Text(widget.title),

        centerTitle: true,

      ),





      body: SingleChildScrollView(


        padding: const EdgeInsets.all(28),



        child: Column(

          children: [



            Text(

              widget.title,

              style: const TextStyle(

                color: Colors.red,

                fontSize:32,

                fontWeight: FontWeight.bold,

              ),

            ),




            Text(
              "${widget.atelier} - ${widget.ligne}",
            ),




            const SizedBox(height:20),




            Chip(

              label: Text(

                "Progression : $controles / $total ($progression%)",

              ),

            ),




            const SizedBox(height:20),




            ...widget.elements.map(

              (e)=>controlCard(e),

            ),




            const SizedBox(height:20),




            TextField(

              controller: commentaireController,

              maxLines:3,


              decoration: const InputDecoration(

                labelText:"Commentaire opérateur",

                border: OutlineInputBorder(),

              ),

            ),





            const SizedBox(height:20),




            SizedBox(

              width:double.infinity,

              height:55,


              child: ElevatedButton(

                onPressed: enregistrer,


                child: const Text(
                  "ENREGISTRER",
                ),

              ),

            )



          ],

        ),

      ),


    );


  }


}