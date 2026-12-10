# Before the End

**Before the End** is a 2D psychological horror detective game. You play Joshua, a former detective called back to investigate a disappearance. The current build displays **Безумие** on the main menu and includes Chapter 1 and the playable Chapter 2 story, **Сосуд**.

## Run on a Windows PC

1. Open the repository on GitHub, click **Code → Download ZIP**, then right-click the downloaded ZIP in File Explorer and choose **Extract All**. [Project on GitHub](https://github.com/erjanhoo/CGaM)
2. Download the **Standard** edition of **Godot 4.7.2** for Windows. Choose **x86_64** on an Intel or AMD 64-bit PC. Extract the Godot ZIP and launch the Godot executable to open the Project Manager. [Godot 4.7.2 downloads](https://godotengine.org/download/archive/4.7.2-stable/)
3. In Godot’s Project Manager, click **Import**. Browse to the folder you extracted in step 1 and select **`project.godot`**. Confirm the import and wait for the editor to finish importing the assets.
4. Press **F5** or click **Run Project** in the top-right toolbar. The game opens on the Russian main menu. **F6** runs whichever scene is open in the editor.
5. Click **Новая игра** (*New Game*). The prologue begins after about two seconds of black screen. Once a checkpoint exists, **Продолжить** (*Continue*) becomes available.

Press **E** at the Chapter 1 credits or select **Глава II** from the main menu after finishing Chapter 1 to start **Сосуд**. Saves from the earlier hospital draft resume at the new Chapter 2 opening.

The repository contains the Godot source project and its assets. Running it from the editor requires only the standard Godot download.

### Controls

| Key | Action |
| --- | --- |
| **WASD** or **arrow keys** | Move |
| **Shift** | Run |
| **E** | Interact, advance field dialogue, or confirm a field dialogue choice |
| **Enter** or **Space** | Advance the phone conversation |
| **F** | Toggle the lantern |
| **J** | Open Joshua’s notebook and evidence board |
| **Esc** | Pause or resume during exploration and dialogue. The pause menu can return to the main menu. |
| **Hold Space for 3 seconds** | Skip the prologue |
| **Hold Backspace** | Skip the current block of dialogue. The game waits at choices. |

### If the game does not start

- **Godot cannot find the project.** Open the extracted project folder and select the `project.godot` file next to the `menu` and `story` folders.
- **The prologue starts without the menu.** Stop the game and use **F5**. The project’s startup scene is `menu/MainMenu.tscn`.
- **Godot reports a graphics driver error.** In the editor, use the renderer selector in the top-right corner to switch from **Forward+** to **Compatibility**. Accept the restart, then press **F5** again.
