import 'package:flutter/material.dart';
import '../app_data.dart';


class AgentMaitriseEmployesPage extends StatefulWidget {

  const AgentMaitriseEmployesPage({super.key});


  @override
  State<AgentMaitriseEmployesPage> createState() =>
      _AgentMaitriseEmployesPageState();

}



class _AgentMaitriseEmployesPageState
    extends State<AgentMaitriseEmployesPage> {



  String selectedCategory = 'Opérateurs';



  final TextEditingController rechercheController =
      TextEditingController();



  String recherche = '';





  List<Map<String,dynamic>> get currentList {


    switch(selectedCategory){


      case 'Opérateurs':
        return AppData.operateurs;


      case 'Leaders':
        return AppData.leaders;


      case 'Polyvalents':
        return AppData.polyvalents;


      default:
        return AppData.techniciens;


    }


  }





  List<Map<String,dynamic>> get listeFiltree {


    if(recherche.trim().isEmpty){

      return currentList;

    }



    final texte =
        recherche.toLowerCase();



    return currentList.where((item){


      return item.values.any((value){


        return value
            .toString()
            .toLowerCase()
            .contains(texte);


      });


    }).toList();


  }






  Color get categoryColor {


    switch(selectedCategory){


      case 'Opérateurs':
        return Colors.blue;


      case 'Leaders':
        return Colors.purple;


      case 'Polyvalents':
        return Colors.teal;


      default:
        return Colors.orange;


    }


  }





  IconData get categoryIcon {


    switch(selectedCategory){


      case 'Opérateurs':
        return Icons.person;


      case 'Leaders':
        return Icons.groups;


      case 'Polyvalents':
        return Icons.group_work;


      default:
        return Icons.engineering;


    }


  }





  String fullName(Map<String,dynamic> e){


    final prenom =
        (e['prenom'] ?? '').toString();


    final nom =
        (e['nom'] ?? '').toString();



    return '$prenom $nom'.trim();


  }





  String getValue(
      Map<String,dynamic> e,
      String key
      ){


    return (e[key] ?? 'Non défini').toString();


  }






  void changerProfil(Map<String,dynamic> employe){



    final profilActuel =
        getValue(employe,'profil');



    final profils =
        AppData.evolutionProfils[profilActuel] ?? [];



    if(profils.isEmpty){


      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          content:
          Text(
            'Aucun changement possible',
          ),

        ),

      );


      return;

    }




    String nouveauProfil =
        profils.first;





    showDialog(

      context: context,


      builder:(context){


        return StatefulBuilder(

          builder:(context,setDialogState){



            return AlertDialog(


              title:
              const Text(
                'Changer de profil',
              ),



              content:Column(


                mainAxisSize:
                MainAxisSize.min,



                children:[



                  Text(
                    'Profil actuel : $profilActuel',
                  ),



                  const SizedBox(
                    height:20,
                  ),




                  DropdownButtonFormField<String>(


                    value:
                    nouveauProfil,



                    decoration:
                    const InputDecoration(

                      border:
                      OutlineInputBorder(),

                      labelText:
                      'Nouveau profil',

                    ),




                    items:
                    profils.map((p){


                      return DropdownMenuItem(

                        value:p,

                        child:
                        Text(p),

                      );


                    }).toList(),




                    onChanged:(value){


                      if(value!=null){


                        setDialogState((){


                          nouveauProfil =
                              value;


                        });


                      }


                    },



                  ),



                ],


              ),



              actions:[



                TextButton(

                  onPressed:(){

                    Navigator.pop(context);

                  },


                  child:
                  const Text(
                    'Annuler',
                  ),


                ),




                ElevatedButton(


                  onPressed:(){


                    setState((){


                      employe['profil'] =
                          nouveauProfil;


                    });



                    Navigator.pop(context);



                  },



                  child:
                  const Text(
                    'Valider',
                  ),


                ),



              ],


            );



          },

        );


      },

    );


  }
   Widget badge(String text, Color color){


    return Container(

      padding:
      const EdgeInsets.symmetric(
        horizontal:12,
        vertical:6,
      ),


      decoration:BoxDecoration(

        color:color,

        borderRadius:
        BorderRadius.circular(20),

      ),


      child:Text(

        text,

        style:
        const TextStyle(

          color:Colors.white,

          fontWeight:
          FontWeight.bold,

          fontSize:12,

        ),

      ),

    );

  }





  Widget categoryBox({

    required String title,

    required int count,

    required IconData icon,

    required Color color,

  }){


    final selected =
        selectedCategory == title;



    return InkWell(

      onTap:(){


        setState((){


          selectedCategory = title;


          rechercheController.clear();


          recherche='';


        });


      },



      child:Container(

        width:240,

        height:130,

        padding:
        const EdgeInsets.all(18),



        decoration:BoxDecoration(

          color:selected
              ? color.withOpacity(0.15)
              : Colors.white,



          borderRadius:
          BorderRadius.circular(22),



          border:Border.all(

            color:selected
                ? color
                : Colors.black12,


            width:selected ? 2 : 1,

          ),

        ),



        child:Row(

          children:[



            CircleAvatar(

              radius:30,

              backgroundColor:
              color,


              child:
              Icon(

                icon,

                color:
                Colors.white,

              ),

            ),




            const SizedBox(width:14),




            Expanded(

              child:Column(

                mainAxisAlignment:
                MainAxisAlignment.center,



                crossAxisAlignment:
                CrossAxisAlignment.start,



                children:[



                  Text(

                    title,

                    style:TextStyle(

                      color:color,

                      fontSize:18,

                      fontWeight:
                      FontWeight.bold,

                    ),

                  ),




                  const SizedBox(height:8),




                  Text(

                    '$count profil(s)',


                    style:
                    const TextStyle(

                      color:
                      Colors.black54,

                    ),

                  ),


                ],

              ),

            )

          ],

        ),

      ),

    );

  }








  Widget employeeCard(Map<String,dynamic> e){



    return Container(


      margin:
      const EdgeInsets.only(bottom:14),



      padding:
      const EdgeInsets.all(18),



      decoration:BoxDecoration(


        color:
        Colors.white,



        borderRadius:
        BorderRadius.circular(22),



        border:Border.all(

          color:
          categoryColor.withOpacity(0.5),

        ),


      ),





      child:Row(


        children:[





          CircleAvatar(


            radius:30,


            backgroundColor:
            categoryColor,



            child:Text(


              fullName(e).isNotEmpty

                  ?
              fullName(e)[0].toUpperCase()

                  :
              '?',



              style:
              const TextStyle(


                color:
                Colors.white,



                fontSize:22,


                fontWeight:
                FontWeight.bold,


              ),


            ),


          ),





          const SizedBox(width:16),





          Expanded(


            child:Column(


              crossAxisAlignment:
              CrossAxisAlignment.start,



              children:[



                Text(


                  fullName(e),


                  style:
                  const TextStyle(


                    fontSize:18,


                    fontWeight:
                    FontWeight.bold,


                  ),


                ),




                const SizedBox(height:8),





                Text(
                  'Matricule : ${getValue(e,"matricule")}',
                ),



                Text(
                  'Profil : ${getValue(e,"profil")}',
                ),




                Text(
                  'Atelier : ${getValue(e,"atelier")}',
                ),




                Text(
                  'Statut : ${getValue(e,"statut")}',
                ),



              ],


            ),


          ),







          PopupMenuButton<String>(



            icon:
            const Icon(Icons.more_vert),





            onSelected:(value){





              if(value=='info'){



                showDialog(


                  context:context,


                  builder:(context)=>AlertDialog(



                    title:
                    const Text(
                      'Informations employé',
                    ),




                    content:
                    Column(


                      mainAxisSize:
                      MainAxisSize.min,



                      crossAxisAlignment:
                      CrossAxisAlignment.start,



                      children:[



                        Text(
                          'Nom : ${fullName(e)}',
                        ),



                        Text(
                          'Matricule : ${getValue(e,"matricule")}',
                        ),




                        Text(
                          'Profil : ${getValue(e,"profil")}',
                        ),




                        Text(
                          'Atelier : ${getValue(e,"atelier")}',
                        ),




                        Text(
                          'Statut : ${getValue(e,"statut")}',
                        ),



                      ],


                    ),



                    actions:[


                      TextButton(


                        onPressed:(){

                          Navigator.pop(context);

                        },


                        child:
                        const Text(
                          'Fermer',
                        ),


                      )


                    ],


                  ),


                );



              }







              else if(value=='profil'){



                changerProfil(e);



              }






              else if(value=='delete'){



                setState((){


                  currentList.remove(e);


                });



              }



            },





            itemBuilder:(context)=>[




              const PopupMenuItem(


                value:'info',


                child:Row(


                  children:[


                    Icon(Icons.info),


                    SizedBox(width:10),


                    Text(
                      'Informations',
                    ),


                  ],


                ),


              ),






              const PopupMenuItem(


                value:'profil',


                child:Row(


                  children:[


                    Icon(
                      Icons.swap_horiz,
                      color:Colors.blue,
                    ),



                    SizedBox(width:10),



                    Text(
                      'Changer de profil',
                    ),


                  ],


                ),


              ),






              const PopupMenuItem(


                value:'delete',


                child:Row(


                  children:[


                    Icon(
                      Icons.delete,
                      color:Colors.red,
                    ),



                    SizedBox(width:10),



                    Text(
                      'Supprimer',
                    ),


                  ],


                ),


              ),



            ],


          ),


        ],


      ),


    );


  }
  Widget selectedListBox(){


    return Container(


      width:
      double.infinity,



      padding:
      const EdgeInsets.all(24),



      decoration:
      BoxDecoration(



        color:
        const Color(0xFFF7F7F7),




        borderRadius:
        BorderRadius.circular(28),




        border:
        Border.all(


          color:
          categoryColor,

          width:2,


        ),



      ),





      child:Column(


        children:[



          Row(



            children:[




              CircleAvatar(



                radius:30,



                backgroundColor:
                categoryColor,



                child:
                Icon(


                  categoryIcon,


                  color:
                  Colors.white,


                ),



              ),





              const SizedBox(width:14),






              Expanded(



                child:Text(



                  selectedCategory,



                  style:TextStyle(



                    color:
                    categoryColor,



                    fontSize:32,



                    fontWeight:
                    FontWeight.bold,


                  ),



                ),


              ),





              badge(



                '${listeFiltree.length}',



                categoryColor,



              ),





            ],


          ),






          const SizedBox(height:22),





          if(listeFiltree.isEmpty)



            const Padding(



              padding:
              EdgeInsets.all(40),




              child:
              Text(
                'Aucun employé trouvé',
              ),



            )



          else



            ...listeFiltree.map(employeeCard),




        ],


      ),



    );



  }









  @override
  Widget build(BuildContext context) {



    final total =

        AppData.operateurs.length +

        AppData.leaders.length +

        AppData.polyvalents.length +

        AppData.techniciens.length;





    return Scaffold(




      backgroundColor:
      const Color(0xFFF4F6F8),






      appBar:
      AppBar(



        title:
        const Text(
          'Agent de Maîtrise - Employés',
        ),



        centerTitle:true,



        backgroundColor:
        Colors.white,



      ),







      body:
      SingleChildScrollView(



        padding:
        const EdgeInsets.all(28),






        child:Column(



          crossAxisAlignment:
          CrossAxisAlignment.start,



          children:[






            const Text(



              'Employés',



              style:
              TextStyle(



                color:
                Colors.red,



                fontSize:36,



                fontWeight:
                FontWeight.bold,



              ),



            ),







            const SizedBox(height:8),






            Text(



              'Total employés : $total',



              style:
              const TextStyle(



                color:
                Colors.black54,



                fontSize:16,



              ),



            ),







            const SizedBox(height:25),







            SizedBox(



              width:500,



              child:
              TextField(



                controller:
                rechercheController,





                onChanged:(value){



                  setState((){



                    recherche=value;



                  });



                },







                decoration:
                InputDecoration(





                  labelText:
                  'Rechercher un employé',






                  hintText:
                  'Matricule, nom, prénom, profil, atelier...',







                  prefixIcon:
                  const Icon(Icons.search),








                  suffixIcon:
                  recherche.isNotEmpty



                      ?



                  IconButton(



                    icon:
                    const Icon(Icons.clear),



                    onPressed:(){



                      rechercheController.clear();



                      setState((){



                        recherche='';



                      });



                    },



                  )



                      :null,







                  border:
                  OutlineInputBorder(



                    borderRadius:
                    BorderRadius.circular(15),



                  ),





                ),



              ),



            ),








            const SizedBox(height:25),







            SizedBox(



              height:140,




              child:
              ListView(



                scrollDirection:
                Axis.horizontal,




                children:[






                  categoryBox(



                    title:
                    'Opérateurs',



                    count:
                    AppData.operateurs.length,



                    icon:
                    Icons.person,



                    color:
                    Colors.blue,



                  ),







                  categoryBox(



                    title:
                    'Leaders',



                    count:
                    AppData.leaders.length,



                    icon:
                    Icons.groups,



                    color:
                    Colors.purple,



                  ),







                  categoryBox(



                    title:
                    'Polyvalents',



                    count:
                    AppData.polyvalents.length,



                    icon:
                    Icons.group_work,



                    color:
                    Colors.teal,



                  ),







                  categoryBox(



                    title:
                    'Techniciens',



                    count:
                    AppData.techniciens.length,



                    icon:
                    Icons.engineering,



                    color:
                    Colors.orange,



                  ),




                ],



              ),



            ),








            const SizedBox(height:25),






            selectedListBox(),






          ],



        ),



      ),




    );



  }









  @override
  void dispose(){



    rechercheController.dispose();



    super.dispose();



  }


}