import 'package:flutter/material.dart';


class ControlCard extends StatefulWidget {

  final String title;
  final String description;
  final String methode;
  final String reference;
  final String? photo;

  final Function(String) onEtatChange;


  const ControlCard({

    super.key,

    required this.title,

    required this.description,

    required this.methode,

    required this.reference,

    this.photo,

    required this.onEtatChange,

  });



  @override
  State<ControlCard> createState() => _ControlCardState();

}




class _ControlCardState extends State<ControlCard> {


  String etat = "Non contrôlé";



  void changerEtat(String nouveauEtat){


    setState(() {

      etat = nouveauEtat;

    });


    widget.onEtatChange(nouveauEtat);


  }





  void afficherAide(){


    showDialog(

      context: context,

      builder: (context){


        return AlertDialog(

          title: const Text(
            "Aide contrôle",
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),


          content: Column(

            mainAxisSize: MainAxisSize.min,

            crossAxisAlignment: CrossAxisAlignment.start,


            children: [


              Text(
                "Contrôle : ${widget.title}",
              ),


              const SizedBox(height:15),


              Text(
                "Description :\n${widget.description}",
              ),


              const SizedBox(height:15),


              Text(
                "Méthode :\n${widget.methode}",
              ),


              const SizedBox(height:15),


              Text(
                "Référence :\n${widget.reference}",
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






  @override
  Widget build(BuildContext context) {


    return Container(


      margin: const EdgeInsets.symmetric(

        vertical:8,

      ),



      padding: const EdgeInsets.all(15),



      decoration: BoxDecoration(


        color: Colors.white,


        borderRadius: BorderRadius.circular(18),


        border: Border.all(

          color: Colors.grey.shade300,

          width:1.5,

        ),


      ),




      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,


        children: [



          Row(

            children: [



              Container(

                padding: const EdgeInsets.all(12),

                decoration: BoxDecoration(

                  color: Colors.green.shade50,

                  borderRadius: BorderRadius.circular(15),

                ),


                child: const Icon(

                  Icons.health_and_safety,

                  color: Colors.green,

                ),


              ),



              const SizedBox(width:15),




              Expanded(

                child: Text(

                  widget.title,

                  style: const TextStyle(

                    fontSize:18,

                    fontWeight:FontWeight.bold,

                  ),

                ),

              ),



              IconButton(

                onPressed: afficherAide,


                icon: const Icon(

                  Icons.help_outline,

                  color: Colors.green,

                ),

              )


            ],

          ),




          const SizedBox(height:15),




          if(widget.photo != null)

          Container(

            width:double.infinity,

            padding: const EdgeInsets.all(12),

            decoration: BoxDecoration(

              color: Colors.blue.shade50,

              borderRadius: BorderRadius.circular(12),

              border: Border.all(

                color: Colors.blue.shade200,

              ),

            ),


            child: Text(

              "📷 Photo : ${widget.photo}",

            ),


          ),





          const SizedBox(height:15),





          Text(

            widget.description,

            style: const TextStyle(

              color: Colors.green,

              fontWeight: FontWeight.bold,

            ),

          ),





          const SizedBox(height:10),




          Row(

            children: [



              Icon(

                etat=="Conforme"

                ? Icons.check_circle

                :

                etat=="Anomalie"

                ? Icons.warning

                :

                Icons.circle,


                color:

                etat=="Conforme"

                ? Colors.green

                :

                etat=="Anomalie"

                ? Colors.red

                :

                Colors.grey,


              ),



              const SizedBox(width:8),




              Text(

                etat,

                style: TextStyle(

                  fontWeight: FontWeight.bold,

                  color:

                  etat=="Conforme"

                  ? Colors.green

                  :

                  etat=="Anomalie"

                  ? Colors.red

                  :

                  Colors.grey,


                ),

              )


            ],

          ),






          const SizedBox(height:15),






          Row(

            children: [



              Expanded(

                child: ElevatedButton.icon(

                  onPressed: (){

                    changerEtat("Conforme");

                  },


                  icon: const Icon(

                    Icons.check,

                  ),


                  label: const Text(

                    "Conforme",

                  ),



                  style: ElevatedButton.styleFrom(

                    backgroundColor: Colors.green,

                    foregroundColor: Colors.white,

                  ),


                ),

              ),





              const SizedBox(width:10),





              Expanded(

                child: ElevatedButton.icon(

                  onPressed: (){


                    changerEtat("Anomalie");


                  },


                  icon: const Icon(

                    Icons.warning,

                  ),


                  label: const Text(

                    "Anomalie",

                  ),



                  style: ElevatedButton.styleFrom(

                    backgroundColor: Colors.red,

                    foregroundColor: Colors.white,

                  ),


                ),

              ),



            ],

          )



        ],


      ),


    );


  }


}