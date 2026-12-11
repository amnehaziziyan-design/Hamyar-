import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(HamyarApp(prefs: prefs));
}

class HamyarApp extends StatefulWidget {
  const HamyarApp({super.key, required this.prefs});
  final SharedPreferences prefs;
  @override
  State<HamyarApp> createState() => _HamyarAppState();
}

class _HamyarAppState extends State<HamyarApp> {
  ThemeMode mode = ThemeMode.light;
  Color seed = const Color(0xff6657d9);
  double fontScale = 1;
  @override
  void initState() {
    super.initState();
    final m = widget.prefs.getString('theme') ?? 'light';
    mode = m == 'dark' ? ThemeMode.dark : m == 'system' ? ThemeMode.system : ThemeMode.light;
    seed = Color(widget.prefs.getInt('seed') ?? 0xff6657d9);
    fontScale = widget.prefs.getDouble('fontScale') ?? 1;
  }
  void changeTheme(ThemeMode v) { setState(() => mode = v); widget.prefs.setString('theme', v.name); }
  void changeSeed(Color v) { setState(() => seed = v); widget.prefs.setInt('seed', v.value); }
  void changeScale(double v) { setState(() => fontScale = v); widget.prefs.setDouble('fontScale', v); }
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'همیار', debugShowCheckedModeBanner: false, themeMode: mode,
    theme: _theme(Brightness.light), darkTheme: _theme(Brightness.dark),
    builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(fontScale)), child: child!)),
    home: MainShell(prefs: widget.prefs, mode: mode, seed: seed, fontScale: fontScale,
      onTheme: changeTheme, onSeed: changeSeed, onScale: changeScale),
  );
  ThemeData _theme(Brightness b) => ThemeData(
    useMaterial3: true, brightness: b, colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: b),
    scaffoldBackgroundColor: b == Brightness.light ? const Color(0xfff7f6fc) : const Color(0xff171624),
    cardTheme: CardThemeData(elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
    fontFamily: 'Roboto',
  );
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.prefs, required this.mode, required this.seed, required this.fontScale, required this.onTheme, required this.onSeed, required this.onScale});
  final SharedPreferences prefs; final ThemeMode mode; final Color seed; final double fontScale;
  final ValueChanged<ThemeMode> onTheme; final ValueChanged<Color> onSeed; final ValueChanged<double> onScale;
  @override State<MainShell> createState() => _MainShellState();
}
class _MainShellState extends State<MainShell> {
  int tab = 0;
  final titles = ['خانه','آموزش','آزمون','برنامه','پروفایل'];
  @override Widget build(BuildContext context) {
    final pages = [HomePage(go: (i) => setState(() => tab = i)), LearnPage(), QuizPage(prefs: widget.prefs), PlannerPage(prefs: widget.prefs), ProfilePage(mode: widget.mode, seed: widget.seed, scale: widget.fontScale, onTheme: widget.onTheme, onSeed: widget.onSeed, onScale: widget.onScale)];
    return Scaffold(appBar: AppBar(title: Row(children:[CircleAvatar(backgroundColor: Theme.of(context).colorScheme.primary, child: const Text('هـ',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold))), const SizedBox(width:10), const Column(crossAxisAlignment:CrossAxisAlignment.start, children:[Text('همیار',style:TextStyle(fontWeight:FontWeight.bold)),Text('همراه تو در مسیر یادگیری',style:TextStyle(fontSize:10))])])),
      body: IndexedStack(index:tab, children:pages),
      bottomNavigationBar: NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const [NavigationDestination(icon:Icon(Icons.home_outlined),label:'خانه'),NavigationDestination(icon:Icon(Icons.menu_book_outlined),label:'آموزش'),NavigationDestination(icon:Icon(Icons.quiz_outlined),label:'آزمون'),NavigationDestination(icon:Icon(Icons.calendar_month_outlined),label:'برنامه'),NavigationDestination(icon:Icon(Icons.person_outline),label:'پروفایل')]),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.go}); final ValueChanged<int> go;
  @override Widget build(BuildContext context) => ListView(padding:const EdgeInsets.all(18),children:[
    Text('سلام، قهرمان یادگیری! ✨',style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.bold)), const SizedBox(height:5), const Text('امروز یک قدم به هدفت نزدیک‌تر شو.'), const SizedBox(height:18),
    Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xff6657d9),Color(0xffa99dff)]),borderRadius:BorderRadius.circular(24)),child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('پیشنهاد امروز',style:TextStyle(color:Colors.white70)),SizedBox(height:8),Text('یادگیری با برنامه، موفقیت با همیار',style:TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.bold)),SizedBox(height:5),Text('برنامه‌ات را ببین و شروع کن.',style:TextStyle(color:Colors.white))])),
    const SizedBox(height:22),const Text('دسترسی سریع',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),const SizedBox(height:12),
    GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:2,mainAxisSpacing:10,crossAxisSpacing:10,childAspectRatio:1.45,children:[_tile(context,'📚','کتابخانه درسی',0),_tile(context,'🧠','آزمون و تمرین',2),_tile(context,'🗓️','برنامه‌ریز من',3),_tile(context,'🎮','بازی‌های آموزشی',1),_tile(context,'🧭','هدایت تحصیلی',1),_tile(context,'💡','آزمایشگاه هوش',1)]),
    const SizedBox(height:20),const Text('مسیر پیشرفت من',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),const SizedBox(height:8),const Card(child:Padding(padding:EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('هدف هفتگی: ۴ ساعت از ۶ ساعت'),SizedBox(height:10),LinearProgressIndicator(value:.67),SizedBox(height:10),Text('هر تلاش کوچک ارزشمند است 🌱')]))),
  ]);
  Widget _tile(BuildContext c,String emoji,String title,int target)=>InkWell(onTap:()=>go(target),child:Card(color:Theme.of(c).colorScheme.surfaceContainerHighest,child:Padding(padding:const EdgeInsets.all(13),child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.center,children:[Text(emoji,style:const TextStyle(fontSize:26)),const SizedBox(height:8),Text(title,style:const TextStyle(fontWeight:FontWeight.bold))]))));
}

class LearnPage extends StatefulWidget { const LearnPage({super.key}); @override State<LearnPage> createState()=>_LearnPageState(); }
class _LearnPageState extends State<LearnPage>{int grade=1;String query='';final subjects=['ریاضی','علوم تجربی','فارسی','مطالعات اجتماعی','زبان انگلیسی','قرآن و هدیه‌های آسمان'];final icons=['🔢','🔬','📝','🌍','🔤','🌱'];@override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(18),children:[Text('کتابخانه درسی 📚',style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.bold)),const Text('پایه و درس موردنظرت را انتخاب کن.'),const SizedBox(height:14),DropdownButtonFormField<int>(value:grade,decoration:const InputDecoration(labelText:'انتخاب پایه',border:OutlineInputBorder()),items:List.generate(9,(i)=>DropdownMenuItem(value:i+1,child:Text('پایه ${i+1}'))),onChanged:(v)=>setState(()=>grade=v??1)),const SizedBox(height:12),TextField(decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'جست‌وجوی درس',border:OutlineInputBorder()),onChanged:(v)=>setState(()=>query=v)),const SizedBox(height:12),...List.generate(subjects.length,(i)=>if(subjects[i].contains(query)) Card(child:ListTile(leading:Text(icons[i],style:const TextStyle(fontSize:25)),title:Text(subjects[i]),subtitle:Text('پایه $grade · درس‌نامه و تمرین'),trailing:const Icon(Icons.chevron_left),onTap:()=>showDialog(context:context,builder:(c)=>AlertDialog(title:Text(subjects[i]),content:const Text('این بخش در نسخه بعدی با محتوای معتبر کتاب، درس‌نامه و پاسخ‌نامه تکمیل می‌شود.'),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('متوجه شدم'))])))))]);}

class QuizPage extends StatefulWidget {const QuizPage({super.key,required this.prefs});final SharedPreferences prefs;@override State<QuizPage> createState()=>_QuizPageState();}
class _QuizPageState extends State<QuizPage>{String level='آسان';int index=0;int? chosen;int score=0;final data={'آسان':[('عدد بعدی چیست؟ ۲، ۴، ۶، ...',['۷','۸','۹'],1,'هر بار ۲ واحد اضافه می‌شود.'),('کدام سیاره به خورشید نزدیک‌تر است؟',['زمین','عطارد','مریخ'],1,'عطارد نزدیک‌ترین سیاره به خورشید است.'),('متر واحد اندازه‌گیری چیست؟',['زمان','طول','جرم'],1,'متر برای اندازه‌گیری طول است.')],'متوسط':[('اگر ۳x برابر ۱۸ باشد، x چند است؟',['۳','۶','۹'],1,'۱۸ تقسیم بر ۳ برابر ۶ است.'),('مجموع زاویه‌های مثلث چند درجه است؟',['۹۰','۱۸۰','۳۶۰'],1,'مجموع زاویه‌های مثلث ۱۸۰ درجه است.')],'پیشرفته':[('جمله پنجم دنباله ۱،۴،۹،۱۶ چیست؟',['۲۰','۲۴','۲۵'],2,'این دنباله مربع عددهاست؛ ۵ به توان ۲ برابر ۲۵ است.') ]};@override Widget build(BuildContext context){final qs=data[level]!;final q=qs[index%qs.length];return ListView(padding:const EdgeInsets.all(18),children:[Text('آزمون و تمرین 🎯',style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.bold)),const SizedBox(height:12),Wrap(spacing:8,children:['آسان','متوسط','پیشرفته'].map((l)=>ChoiceChip(label:Text(l),selected:level==l,onSelected:(_)=>setState((){level=l;index=0;chosen=null;score=0;}))).toList()),const SizedBox(height:20),Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('سؤال ${index+1} · سطح $level'),const SizedBox(height:14),Text(q.$1,style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold)),const SizedBox(height:12),...List.generate(q.$2.length,(i)=>Padding(padding:const EdgeInsets.only(bottom:8),child:OutlinedButton(onPressed:chosen==null?()=>setState(()=>chosen=i):null,style:OutlinedButton.styleFrom(backgroundColor:chosen==i?(i==q.$3?Colors.green.shade100:Colors.red.shade100):null),child:SizedBox(width:double.infinity,child:Text(q.$2[i]))))),if(chosen!=null)Text((chosen==q.$3?'آفرین! پاسخ درست است. ':'پاسخ درست: ${q.$2[q.$3]} · ')+q.$4),const SizedBox(height:12),FilledButton(onPressed:chosen==null?null:()=>setState((){if(chosen==q.$3)score++;index++;chosen=null;}),child:Text('سؤال بعدی · امتیاز $score'))])))]);}}

class PlannerPage extends StatefulWidget{const PlannerPage({super.key,required this.prefs});final SharedPreferences prefs;@override State<PlannerPage> createState()=>_PlannerPageState();}
class _PlannerPageState extends State<PlannerPage>{List<String> tasks=[];List<bool> done=[];final ctrl=TextEditingController();@override void initState(){super.initState();tasks=widget.prefs.getStringList('tasks')??['مرور ریاضی','خواندن علوم','تمرین فارسی'];done=List.generate(tasks.length,(i)=>false);}@override Widget build(BuildContext context){final n=done.where((v)=>v).length;return ListView(padding:const EdgeInsets.all(18),children:[Text('برنامه امروز من 🗓️',style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.bold)),const SizedBox(height:8),Text('پیشرفت امروز: ${tasks.isEmpty?0:(n*100~/tasks.length)}٪'),const SizedBox(height:8),LinearProgressIndicator(value:tasks.isEmpty?0:n/tasks.length),const SizedBox(height:16),...List.generate(tasks.length,(i)=>Card(child:CheckboxListTile(value:done[i],title:Text(tasks[i]),onChanged:(v)=>setState(()=>done[i]=v??false)))),const SizedBox(height:12),TextField(controller:ctrl,decoration:InputDecoration(hintText:'کار جدید، مثلاً مرور علوم',suffixIcon:IconButton(icon:const Icon(Icons.add),onPressed:addTask),border:const OutlineInputBorder()),onSubmitted:(_)=>addTask()),]);}void addTask(){final s=ctrl.text.trim();if(s.isEmpty)return;setState((){tasks.add(s);done.add(false);ctrl.clear();});widget.prefs.setStringList('tasks',tasks);}}

class ProfilePage extends StatelessWidget{const ProfilePage({super.key,required this.mode,required this.seed,required this.scale,required this.onTheme,required this.onSeed,required this.onScale});final ThemeMode mode;final Color seed;final double scale;final ValueChanged<ThemeMode> onTheme;final ValueChanged<Color> onSeed;final ValueChanged<double> onScale;@override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(18),children:[Text('پروفایل و تنظیمات 👤',style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.bold)),const Card(child:ListTile(leading:CircleAvatar(child:Icon(Icons.school)),title:Text('دانش‌آموز همیار'),subtitle:Text('همراه تو در مسیر یادگیری'))),const SizedBox(height:10),const Text('حالت نمایش',style:TextStyle(fontWeight:FontWeight.bold)),Wrap(spacing:8,children:[('روشن',ThemeMode.light),('تیره',ThemeMode.dark),('خودکار',ThemeMode.system)].map((e)=>ChoiceChip(label:Text(e.$1),selected:mode==e.$2,onSelected:(_)=>onTheme(e.$2))).toList()),const SizedBox(height:18),const Text('رنگ برنامه',style:TextStyle(fontWeight:FontWeight.bold)),Wrap(spacing:8,children:[const Color(0xff6657d9),const Color(0xff2878cf),const Color(0xff218c69),const Color(0xffdf725f)].map((c)=>InkWell(onTap:()=>onSeed(c),child:CircleAvatar(backgroundColor:c,child:seed.value==c.value?const Icon(Icons.check,color:Colors.white):null))).toList()),const SizedBox(height:18),const Text('اندازه نوشته',style:TextStyle(fontWeight:FontWeight.bold)),Slider(value:scale,min:.9,max:1.2,onChanged:onScale),const SizedBox(height:18),const Card(child:Padding(padding:EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('درباره همیار',style:TextStyle(fontWeight:FontWeight.bold)),SizedBox(height:6),Text('نسخه اولیه اپلیکیشن آموزشی پایه اول تا نهم'),Text('تهیه‌کننده: ملیکا طالبی')])))]);}
