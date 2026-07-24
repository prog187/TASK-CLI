abstract interface class Storage<T>{
   Future<void> save(List<T> item);
   Future <List<T>>load();
}