
enum Priority{
  low,
  medium,
  high
}
Priority convertToEnum(String str){
   return Priority.values.firstWhere((item)=>item.name==str);

}