import java.util.Iterator;
import java.util.LinkedList;

public class Playlist {
    private LinkedList<Song> playlist;

    public Playlist() {
        playlist = new LinkedList<>();
    }

    public void displayPlaylist() {
        for (Song song : playlist) {
            System.out.println(song);
        }
    }

    public void addSong(int index, Song song) {
        playlist.add(index, song);
    }

    public void deleteSong(String title) {
        Iterator<Song> iterator = playlist.iterator();
        while (iterator.hasNext()) {
            if (iterator.next().getTitle().equals(title)) {
                iterator.remove();
            }
        }
    }

    public void moveSong(int oldIndex, int newIndex) {
        Song movedSong = playlist.get(oldIndex);
        playlist.remove(oldIndex);
        if (newIndex > oldIndex) { //handling in case index shifted positions after removal of old index
            newIndex--;
        }
        playlist.add(newIndex, movedSong);
    }

    public void filterBySinger(String singer) {
        for (Song song : playlist) {
            if (song.getSinger().equals(singer)) {
                System.out.println(song);
            }
        }
    }

    public void reversePlaylist() {
        LinkedList<Song> reversedPlaylist = new LinkedList<>();
        for (int i = playlist.size() - 1; i >= 0; i--) {
            reversedPlaylist.add(playlist.get(i));
        }
        playlist = reversedPlaylist;
    }
}
