
abstract class Repository <T>{
  void add(T item);
  void delete(int index);
  //void displayAllTasks();
  List<T> sortByPriority();
  List<T> sortByDate();
  List<T> getAllTasks();
  void markAsCompleted(int index);
}