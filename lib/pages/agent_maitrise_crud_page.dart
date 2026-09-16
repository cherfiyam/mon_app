import 'package:flutter/material.dart';
import '../app_data.dart';

class AgentMaitriseCrudPage extends StatefulWidget {
  final String title;
  final String type;
  final IconData icon;
  final Color color;

  const AgentMaitriseCrudPage({
    super.key,
    required this.title,
    required this.type,
    required this.icon,
    required this.color,
  });

  @override
  State<AgentMaitriseCrudPage> createState() =>
      _AgentMaitriseCrudPageState();
}

class _AgentMaitriseCrudPageState
    extends State<AgentMaitriseCrudPage> {

  final Map<String, TextEditingController> controllers = {};

  final TextEditingController rechercheController =
      TextEditingController();

  String recherche = '';

  String statut = 'Actif';


  List<Map<String, dynamic>> get data {

    switch (widget.type) {

      case 'Leader':
        return AppData.leaders;

      case 'Opérateur':
        return AppData.operateurs;

      case 'Polyvalent':
        return AppData.polyvalents;

      case 'Technicien':
        return AppData.techniciens;

      case 'Zone':
        return AppData.zones;

      case 'Ligne':
        return AppData.lignes;

      case 'Poste':
        return AppData.postes;

      case 'Équipe':
        return AppData.equipes;

      default:
        return [];
    }
  }



  // ===========================
  // RECHERCHE
  // ===========================

  List<Map<String, dynamic>> get dataFiltree {

    if (recherche.trim().isEmpty) {
      return data;
    }


    final texte = recherche.toLowerCase();


    return data.where((item) {

      return item.values.any((value) {

        return value
            .toString()
            .toLowerCase()
            .contains(texte);

      });

    }).toList();

  }




  bool get isCompte {

    return widget.type == 'Leader' ||
        widget.type == 'Opérateur' ||
        widget.type == 'Polyvalent' ||
        widget.type == 'Technicien';

  }




  List<String> get fields {

    if (isCompte) {

      return [
        'matricule',
        'nom',
        'prenom',
        'secteur',
        'atelier'
      ];

    }


    switch(widget.type){

      case 'Zone':
        return [
          'code',
          'nom',
          'description',
          'responsable'
        ];


      case 'Ligne':
        return [
          'code',
          'nom',
          'zone',
          'equipeDefaut',
          'nombrePostes'
        ];


      case 'Poste':
        return [
          'nom',
          'ligne',
          'zone',
          'typePoste',
          'epiObligatoire'
        ];


      case 'Équipe':
        return [
          'nom',
          'horaireDebut',
          'horaireFin'
        ];


      default:
        return ['nom'];

    }

  }





  String label(String key){

    switch(key){

      case 'matricule':
        return 'Matricule';

      case 'nom':
        return 'Nom';

      case 'prenom':
        return 'Prénom';

      case 'secteur':
        return 'Secteur';

      case 'atelier':
        return 'Atelier';

      case 'profil':
        return 'Profil';

      case 'statut':
        return 'Statut';

      case 'code':
        return 'Code';

      case 'description':
        return 'Description';

      case 'responsable':
        return 'Responsable';

      case 'zone':
        return 'Zone';

      case 'ligne':
        return 'Ligne';

      case 'equipeDefaut':
        return 'Équipe par défaut';

      case 'nombrePostes':
        return 'Nombre de postes';

      case 'typePoste':
        return 'Type de poste';

      case 'epiObligatoire':
        return 'EPI obligatoire';

      case 'horaireDebut':
        return 'Heure début';

      case 'horaireFin':
        return 'Heure fin';


      default:
        return key;
    }

  }




  void initControllers(){

    for(final field in fields){

      controllers.putIfAbsent(
          field,
          ()=>TextEditingController()
      );

    }

  }



  void clearControllers(){

    for(final c in controllers.values){

      c.clear();

    }

    statut='Actif';

  }




  Widget badge(String text, Color color){

    return Container(

      padding:
      const EdgeInsets.symmetric(
          horizontal:12,
          vertical:6
      ),


      decoration:BoxDecoration(

        color:color,

        borderRadius:
        BorderRadius.circular(18),

      ),


      child:Text(

        text,

        style:const TextStyle(

          color:Colors.white,

          fontWeight:FontWeight.bold,

          fontSize:12,

        ),

      ),

    );

  }
    Widget inputField(String field) {

    return SizedBox(
      width:280,

      child:TextField(

        controller:controllers[field],

        decoration:InputDecoration(

          labelText:label(field),

          border:
          const OutlineInputBorder(),

        ),

      ),

    );

  }




  void openForm({
    Map<String,dynamic>? item,
    int? index
  }) {


    initControllers();


    if(item!=null){

      for(final field in fields){

        controllers[field]!.text =
            (item[field] ?? '').toString();

      }


      statut =
          item['statut'] ?? 'Actif';


    }else{

      clearControllers();

    }



    showDialog(

      context:context,

      builder:(_){

        return StatefulBuilder(

          builder:(context,setDialogState){


            return AlertDialog(

              title:Text(

                item==null
                    ? 'Ajouter ${widget.type}'
                    : 'Modifier ${widget.type}',

                style:const TextStyle(

                  color:Colors.red,

                  fontWeight:FontWeight.bold,

                ),

              ),



              content:SizedBox(

                width:650,

                child:SingleChildScrollView(

                  child:Wrap(

                    spacing:14,

                    runSpacing:14,

                    children:[


                      ...fields.map(inputField),


                      SizedBox(

                        width:280,

                        child:
                        DropdownButtonFormField<String>(

                          value:statut,

                          decoration:
                          const InputDecoration(

                            labelText:'Statut',

                            border:
                            OutlineInputBorder(),

                          ),


                          items:
                          const [

                            DropdownMenuItem(

                              value:'Actif',

                              child:
                              Text('Actif'),

                            ),


                            DropdownMenuItem(

                              value:'Inactif',

                              child:
                              Text('Inactif'),

                            ),

                          ],


                          onChanged:(v){

                            if(v!=null){

                              setDialogState((){

                                statut=v;

                              });

                            }

                          },

                        ),

                      )

                    ],

                  ),

                ),

              ),



              actions:[


                TextButton(

                  onPressed:(){

                    Navigator.pop(context);

                  },

                  child:
                  const Text('Annuler'),

                ),



                ElevatedButton.icon(

                  icon:
                  const Icon(Icons.save),


                  label:
                  const Text('Enregistrer'),


                  style:
                  ElevatedButton.styleFrom(

                    backgroundColor:
                    widget.color,

                    foregroundColor:
                    Colors.white,

                  ),



                  onPressed:(){


                    final newItem =
                    <String,dynamic>{};



                    for(final field in fields){

                      newItem[field] =
                          controllers[field]!
                              .text
                              .trim();

                    }



                    newItem['statut']=statut;



                    if(isCompte){

                      newItem['profil']=widget.type;

                      newItem['zone']=
                          newItem['atelier'];

                      newItem['ligne']=
                          newItem['atelier'];

                      newItem['poste']=
                          newItem['secteur'];

                    }



                    setState((){


                      if(item==null){

                        data.add(newItem);


                      }else{

                        data[index!]=newItem;

                      }


                    });



                    Navigator.pop(context);


                  },

                )


              ],

            );


          },

        );


      },

    );


  }





  void deleteItem(int index){

    setState((){

      data.removeAt(index);

    });

  }




  void duplicateItem(int index){


    final copy =
    Map<String,dynamic>.from(data[index]);



    if(copy.containsKey('nom')){

      copy['nom'] =
          '${copy['nom']} copie';

    }


    if(copy.containsKey('matricule')){

      copy['matricule'] =
          '${copy['matricule']}_COPY';

    }



    setState((){

      data.insert(index+1,copy);

    });


  }





  void toggleStatut(int index){

    setState((){

      data[index]['statut'] =
          data[index]['statut']=='Actif'
              ? 'Inactif'
              : 'Actif';

    });

  }






  List<String> tableColumns(){

    if(isCompte){

      return [

        'matricule',
        'nom',
        'prenom',
        'profil',
        'secteur',
        'atelier',
        'statut'

      ];

    }



    return [

      'nom',
      'statut'

    ];

  }






  Widget dataTable(){


    final columns =
        tableColumns();



    return Container(

      width:double.infinity,

      padding:
      const EdgeInsets.all(22),


      decoration:BoxDecoration(

        color:
        const Color(0xFFF7F7F7),

        borderRadius:
        BorderRadius.circular(22),

      ),



      child:SingleChildScrollView(

        scrollDirection:
        Axis.horizontal,


        child:DataTable(


          columns:[


            ...columns.map(

                    (c)=>DataColumn(

                    label:Text(label(c))

                )

            ),



            const DataColumn(
                label:Text('Action')
            )

          ],




          rows:

          List.generate(
              dataFiltree.length,

                  (index){


                final item =
                dataFiltree[index];


                final vraiIndex =
                data.indexOf(item);



                return DataRow(

                    cells:[


                      ...columns.map((c){


                        final value =
                        (item[c]??'')
                            .toString();



                        if(c=='statut'){

                          return DataCell(

                            badge(

                              value,

                              value=='Actif'
                                  ? Colors.green
                                  : Colors.red,

                            ),

                          );

                        }



                        return DataCell(
                            Text(value)
                        );


                      }),




                      DataCell(

                        PopupMenuButton(

                          icon:
                          const Icon(Icons.more_vert),


                          itemBuilder:(context)=>[


                            PopupMenuItem(

                              child:
                              const Text(
                                  'Modifier'
                              ),

                              onTap:(){

                                openForm(

                                  item:item,

                                  index:vraiIndex,

                                );

                              },

                            ),



                            PopupMenuItem(

                              child:
                              const Text(
                                  'Dupliquer'
                              ),

                              onTap:(){

                                duplicateItem(
                                    vraiIndex
                                );

                              },

                            ),



                            PopupMenuItem(

                              child:
                              const Text(
                                  'Supprimer'
                              ),

                              onTap:(){

                                deleteItem(
                                    vraiIndex
                                );

                              },

                            ),


                          ],

                        ),

                      )


                    ]

                );


              }

          ),

        ),

      ),

    );


  }






  @override
  void dispose(){

    for(final c in controllers.values){

      c.dispose();

    }


    rechercheController.dispose();


    super.dispose();

  }






  @override
  Widget build(BuildContext context){


    initControllers();



    return Scaffold(


      backgroundColor:
      const Color(0xFFF4F6F8),



      appBar:AppBar(

        title:
        Text(widget.title),

        centerTitle:true,

      ),




      body:SingleChildScrollView(

        padding:
        const EdgeInsets.all(28),



        child:Column(


          crossAxisAlignment:
          CrossAxisAlignment.start,


          children:[



            Text(

              widget.title,

              style:
              const TextStyle(

                fontSize:34,

                fontWeight:
                FontWeight.bold,

                color:Colors.red,

              ),

            ),




            const SizedBox(height:20),




            SizedBox(

              width:500,


              child:TextField(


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
                  'Matricule, nom, prénom, profil...',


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

                      :

                  null,



                  border:
                  OutlineInputBorder(

                    borderRadius:
                    BorderRadius.circular(15),

                  ),

                ),

              ),

            ),




            const SizedBox(height:20),




            ElevatedButton.icon(

              onPressed:(){

                openForm();

              },


              icon:
              const Icon(Icons.add),


              label:
              Text(
                  'Ajouter ${widget.type}'
              ),

              style:
              ElevatedButton.styleFrom(

                backgroundColor:
                widget.color,

                foregroundColor:
                Colors.white,

              ),

            ),




            const SizedBox(height:25),




            dataTable()


          ],

        ),

      ),

    );

  }

}