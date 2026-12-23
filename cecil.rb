# For the community mod loader (Patch/Patch.rb that loads Patch/**/*.rb)
# Lives in Patch/Cecil/ with its Pictures, Scenes and Words folders.
# Includes the Chaos Black Alice mod (a new form for the ally Black Alice).

# Loads once per game session, however many loaders run it
unless $MOE_CECIL_LOADED
$MOE_CECIL_LOADED = true


#==============================================================================
# Where the mod's files live: Patch/Cecil/ (Pictures, Scenes, Words) when that
# folder exists, else Patch/ as in earlier versions.
#==============================================================================
module MoeHome
  ROOT = File.directory?("Patch/Cecil") ? "Patch/Cecil/" : "Patch/"
end

#==============================================================================
# Crash guard: a mistake in the mod's own steps (a missing file, a changed
# event, an odd save) is written to cecil_errors.txt and that step is skipped,
# so the game goes on as it would without the mod instead of closing.
#==============================================================================
module MoeGuard
  @seen = {}
  def self.log(e, where)
    key = "#{where}:#{e.class}:#{e.message}"
    return if @seen[key]
    @seen[key] = true
    File.open("cecil_errors.txt", "ab") do |f|
      t = "*Caught #{Time.now} (#{where}, the game went on)\n#{e.class}: #{e.message}\n" + (e.backtrace || [])[0, 6].join("\n") + "\n\n"
      t.force_encoding("ASCII-8BIT") rescue nil
      f.write(t)
    end
  rescue Exception
    nil
  end
end
#==============================================================================
# Mask of Envy aka Change Character's Portrait in Dialogues and also graphics v1.4
#------------------------------------------------------------------------------
#   - Uses alias chaining to avoid conflicts with other mods.
#   - Configurable via a module (no global pollution).
#   - Optional debug mode.
#   - Works.
#   - Variables, switches as conditions.
#   - Little cumbersome to config, but working conditional character graphic change.
#   - If you want to remove the mod plz scroll down to line 83.
#==============================================================================

module CharacterVisualManager
  DEBUG = false
  
  CONFIG = {
  # SECTION 1 - PORTRAITS
  # Portraits for changing in dialogues only. They are not tied to characters themselves, so it is how it is.
  # Scroll down to 
  portraits: {
    "ruka_fc1" => {
      replacements: [
        { # Hakuto Cecil (persona 3) - overrides every other tier
          condition: { persona: [1, 3] },
          face: "face6",
          indexes: [0]
        },
        { # Undressed - face1-nude
          condition: { and: [ { nude: true }, { variable: [1001, :<, 19] } ] },
          face: "face1-nude",
          indexes: [0]
        },
        { # Tier 1
          condition: { variable: [1001, :<, 19] }, # Part 1
          face: "face1",
          indexes: [0] # Portraits start with index 0, so 1 here is the SECOND portrait in that file
        },
        { # Undressed - face2-nude
          condition: { and: [ { nude: true }, { 
            and: [
              { variable: [1001, :>=, 19] }, 
              { variable: [1001, :<, 40] }   
            ]
          } ] },
          face: "face2-nude",
          indexes: [0]
        },
        { # Tier 2
          condition: { 
            and: [
              { variable: [1001, :>=, 19] }, # Part 2
              { variable: [1001, :<, 40] }   # clueless naivete is gone
            ]
          },
          face: "face2",
          indexes: [0] # First portrait in `ruka_fc2`
        },
        { # Tier 3.5 - added: Heaven or Hell route cleared at least once
          condition: {
            and: [
              { variable: [1001, :>=, 40] }, # After the Great Decision
              { variable: [1143, :<, 21] },
              { or: [ { switch: 7096 }, { switch: 7097 } ] } # Heaven (7096) or Hell (7097) route ending seen at least once
            ]
          },
          face: "face4",
          indexes: [0]
        },
        { # Undressed - face3-nude
          condition: { and: [ { nude: true }, {
            and: [
              { variable: [1001, :>=, 40] }, 
              { variable: [1143, :<, 21] },
            ]
          } ] },
          face: "face3-nude",
          indexes: [0]
        },
        { # Tier 3
          condition: {
            and: [
              { variable: [1001, :>=, 40] }, # Part 3, Luka is pressured by Great Decision and serious
              { variable: [1143, :<, 21] },
            ]
          },
          
          face: "face3",
          indexes: [0]
        },
        { # Tier 4
          condition: { 
          and: [  # Syntax is a bit tight with those `and`, but it is worth.
              { variable: [1001, :>=, 40] }, # Part 3, Route 3
              { variable: [1143, :>=, 21] },   # When hope shines again
              { variable: [1143, :<, 25] },
              ]
          },
          face: "face5",
          indexes: [0]
        },
        { # Tier 5
          condition: { 
          and: [
          { variable: [1001, :>=, 40] }, # Part 3
          { variable: [1143, :>=, 25] }   # Peace
              ]
          },
          face: "face7",
          indexes: [0]
        },
        { # Fallback (optional)
          face: "face2",
          indexes: [0]
        }
      ]
    }
    },
    
    # SECTION 2 - CHARACTER GRAPHICS AND PORTRAIT FOR MENUS
    # For menus and how character looks on the map
    # Currently, variables are the same as above, and so are portraits. But they don't really need to be coupled. 
    graphics: {
      1 => { # Actor ID 1, Luka
        conditions: [
        # IN CASE OF REMOVING THE MOD, CHANGE 10000 to 1, then load and save the game:
          { 
            condition: { variable: [1001, :>, 10000] },
            graphic: ["Main01_cip", 0, "ruka_fc1", 0]
          },
          # TO RESET LUKA'S GRAPHICS TO DEFAULT!
          # For other character it'd needed to do the same, yeah...
          # Because graphics&portrait changes are baked into saves. But you do you.
          { # Hakuto Cecil (persona 3) - overrides every other tier
            condition: { persona: [1, 3] },
            graphic: ["$sprite4", 0, "face6", 0] # sprite4 = Hakuto
          },
          { # Undressed - face1-nude / sprite1-nude
            condition: { and: [ { nude: true }, { variable: [1001, :<, 19] } ] },
            graphic: ["$sprite1-nude", 0, "face1-nude", 0]
          },
          { 
            condition: { variable: [1001, :<, 19] }, # Part 1
            # Uses same parameters as Game_Interpreter.command_322
            # [name, index, face_name, face_index]
            graphic: ["$sprite1", 0, "face1", 0] # sprite1 = basic outfit  # Main01_cip, INDEX 0 is Luka, normalest one
          },
          { # Undressed - face2-nude / sprite1-nude
            condition: { and: [ { nude: true }, { 
            and: [
              { variable: [1001, :>=, 19] }, 
              { variable: [1001, :<, 40] }
            ]
          } ] },
            graphic: ["$sprite1-nude", 0, "face2-nude", 0]
          },
          { 
            condition: { 
            and: [
              { variable: [1001, :>=, 19] }, # Part 2
              { variable: [1001, :<, 40] }
            ]
          },
            graphic: ["$sprite1", 0, "face2", 0] # sprite1 = basic outfit # Pretty much the same, portrait changed to reflect config above.
          },
          { # Added: Heaven or Hell route cleared at least once
            condition: {
            and: [
              { variable: [1001, :>=, 40] }, # After the Great Decision
              { variable: [1143, :<, 21] },
              { or: [ { switch: 7096 }, { switch: 7097 } ] } # Heaven (7096) or Hell (7097) route ending seen at least once
            ]
          },
            graphic: ["$sprite2", 0, "face4", 0] # sprite2 = wings
          },
          { # Undressed - face3-nude / sprite1-nude
            condition: { and: [ { nude: true }, { 
            and: [
              { variable: [1001, :>=, 40] }, 
              { variable: [1143, :<, 21] }
            ]
          } ] },
            graphic: ["$sprite1-nude", 0, "face3-nude", 0]
          },
          { 
            condition: { 
            and: [
              { variable: [1001, :>=, 40] }, # Part 3,
              { variable: [1143, :<, 21] }
            ]
          },
            graphic: ["$sprite1", 0, "face3", 0] # sprite1 = basic outfit 
          },
          { 
            condition: { 
            and: [
              { variable: [1001, :>=, 40] }, # Part 3, Route 3
              { variable: [1143, :>=, 21] },
              { variable: [1143, :<, 25] },
              ]
          },
            graphic: ["$sprite3", 0, "face5", 0] # sprite3 = stage 5
          },
          { 
            condition: { 
          and: [
          { variable: [1001, :>=, 40] }, # Part 3
          { variable: [1143, :>=, 25] }   # Peace
              ]
          },
            graphic: ["$sprite5", 0, "face7", 0] # sprite5 = ending undressed
          },
        ]
      }
    }
  }
  
  def self.update_visuals
    CONFIG[:graphics].each do |actor_id, config|
      actor = $game_actors[actor_id]
      next unless actor
      
      config[:conditions].each do |entry|
        if CharacterVisualManager.evaluate_condition(entry[:condition])
          # Directly use RPG Maker's method
          actor.set_graphic(*entry[:graphic])
          puts "Updated actor #{actor_id} graphics to #{entry[:graphic]}" if CharacterVisualManager::DEBUG
          break
        end
      end
    end
  end
  # Moved this method inside the module
  def self.evaluate_condition(cond)
    return true unless cond
    
    case cond
    when Hash
      if cond[:and]
        cond[:and].all? { |c| evaluate_condition(c) }
      elsif cond[:or]
        cond[:or].any? { |c| evaluate_condition(c) }
      elsif cond[:variable]
        var_id, op, value = cond[:variable]
        $game_variables[var_id].send(op, value)
      elsif cond[:switch]
        $game_switches[cond[:switch]]
      elsif cond.key?(:nude)
        ($game_system.moe_nude == true) == cond[:nude]
      elsif cond[:persona]
        aid, pid = cond[:persona]
        $game_actors[aid] && $game_actors[aid].id == pid
      end
    else
      true
    end
  end
end

class Game_Interpreter
  alias execute_command_face_randomizer execute_command
  def execute_command
    if @list[@index].code == 101
      face_name = @list[@index].parameters[0]
      config = CharacterVisualManager::CONFIG[:portraits][face_name]
      
      if config
        selection = find_matching_replacement(config[:replacements])
        
        # Only when the face file exists; otherwise the original face (or the
        # Character Creation hero's face) stays. The event data is not changed.
        if selection && MoePictureOverride.resolve("Graphics/Faces/" + selection[:face].to_s) !~ /\AGraphics\//i
          i = @index
          orig = @list[i]
          cmd = RPG::EventCommand.new(orig.code, orig.indent, orig.parameters.dup)
          cmd.parameters[0] = selection[:face]
          cmd.parameters[1] = selection[:indexes].sample
          @list[i] = cmd
          begin
            return execute_command_face_randomizer
          ensure
            @list[i] = orig
          end
        end
      end
    end
    execute_command_face_randomizer
  end
  
  private
  
  def find_matching_replacement(replacements)
    replacements.find do |r|
      next true unless r[:condition] # Fallback if no condition
      evaluate_condition(r[:condition])
    end
  end
  
  def evaluate_condition(cond)
    case cond
    when Hash
      if cond[:and]
        cond[:and].all? { |c| evaluate_condition(c) }
      elsif cond[:or]
        cond[:or].any? { |c| evaluate_condition(c) }
      elsif cond[:variable]
        var_id, op, value = cond[:variable]
        $game_variables[var_id].send(op, value)
      elsif cond[:switch]
        $game_switches[cond[:switch]]
      elsif cond.key?(:nude)
        ($game_system.moe_nude == true) == cond[:nude]
      elsif cond[:persona]
        aid, pid = cond[:persona]
        $game_actors[aid] && $game_actors[aid].id == pid
      end
    else
      true
    end
  end
end


#--------------------------------------------------------------------------
# Save/Load hooks for graphics change
#--------------------------------------------------------------------------
class Scene_Load < Scene_File
  alias char_visual_on_load_success on_load_success
  def on_load_success
    char_visual_on_load_success
    CharacterVisualManager.update_visuals
  end
end

#--------------------------------------------------------------------------
# Map change handling for graphics change
#--------------------------------------------------------------------------
class Game_Player
  alias char_visual_update update
  def update
    char_visual_update
    if @last_map_id != $game_map.map_id
      CharacterVisualManager.update_visuals
      @last_map_id = $game_map.map_id
    end
  end
end

#==============================================================================
# Picture override: Patch/Pictures/ replaces Graphics/Pictures/
# Original files are never modified. Remove a file to restore the original.
#==============================================================================
module MoePictureOverride
  BASE = "graphics/pictures/"
  FACES = "graphics/faces/"
  CHARS = "graphics/characters/"
  DIR  = MoeHome::ROOT + "Pictures/"
  EXTS = ["", ".png", ".jpg", ".jpeg", ".bmp"]

  # answers kept a short while (CACHE_FRAMES), so per-frame callers (event
  # graphics, battle lines) don't ask the disk every frame; a file added while
  # the game runs is still found within that time
  CACHE_FRAMES = 120
  @memo = {}

  def self.resolve(path)
    # Non-override graphics (including title backgrounds) need no frame cache.
    return path unless path.is_a?(String)
    low = path.downcase
    return path unless low.start_with?(BASE, FACES, CHARS, "graphics/titles1/")
    begin
      now = Graphics.respond_to?(:frame_count) ? Graphics.frame_count : nil
    rescue StandardError
      now = nil
    end
    return resolve_now(path) unless now.is_a?(Integer)
    hit = @memo[path]
    return hit[1] if hit && now - hit[0] < CACHE_FRAMES && now >= hit[0]
    @memo.clear if @memo.size > 2000
    r = resolve_now(path)
    @memo[path] = [now, r]
    r
  end

  def self.flush
    @memo.clear
  end

  def self.resolve_now(path)
    low = path.downcase
    base = File.basename(path)
    if low.start_with?(FACES) && base =~ /\A(face\d+)(-nude)?\z/i
      names = [base]
      names << $1 if $2
    elsif low.start_with?(CHARS) && base =~ /\A[\$!]*((sprite\d+|sprite-pub)(-nude)?)\z/i
      names = [$1]
      names << $2 if $3
    elsif low.start_with?(BASE)
      names = [path[BASE.length..-1]]
    else
      return path
    end
    names.each do |nm|
      EXTS.each do |ext|
        t = DIR + nm + ext
        return t if File.file?(t)
      end
    end
    path
  rescue
    path
  end
end

class Bitmap
  class << self
    alias moe_override_new new
    def new(*args)
      if args.size == 1 && args[0].is_a?(String)
        args = [MoePictureOverride.resolve(args[0])]
      end
      moe_override_new(*args)
    end
  end
end

#==============================================================================
# Pictures of any size from Patch/Pictures
#   Faces (faceN / faceN-nude) that are not a face sheet (96x96 cells, at most
#   384x192): the whole picture is smoothly shrunk (2x2 averaging) into the
#   first 96x96 cell, nothing cut off.
#   Other pictures larger than the screen (CG, cut-ins, H-attack pictures,
#   scene pictures): smoothly shrunk to fit 640x480 and centred on a 640x480 canvas,
#   so they show whole, like the game's own 640x480 pictures.
#==============================================================================
module MoeFit
  SCREEN_W = 640
  SCREEN_H = 480

  def self.face_sheet?(w, h)
    w <= 384 && h <= 192 && w % 96 == 0 && h % 96 == 0
  end

  # how much of the picture the face square takes (1.0 = full short side).
  # Smaller = closer zoom on the face.
  FACE_ZOOM = 0.72

  # top of the visible (non-transparent) part, and its horizontal centre,
  # found on a 64x64 thumbnail so it stays fast
  def self.subject_box(bmp)
    w, h = bmp.width, bmp.height
    t = Bitmap.new(64, 64)
    t.stretch_blt(t.rect, bmp, bmp.rect)
    top = nil; left = 64; right = -1
    64.times do |y|
      64.times do |x|
        next unless t.get_pixel(x, y).alpha > 32
        top ||= y
        left = x if x < left
        right = x if x > right
      end
    end
    t.dispose
    return [w / 2.0, 0] unless top
    [(left + right + 1) / 2.0 * w / 64, top * h / 64]
  rescue
    [w / 2.0, 0]
  end

  # 2:1 shrink that averages 2x2 pixels (four offset copies blended at
  # 1, 1/2, 1/3, 1/4 opacity = an even average), instead of skipping pixels
  TAPS = [[0, 0, 255], [1, 0, 128], [0, 1, 85], [1, 1, 64]]
  def self.half(src)
    dst = Bitmap.new(src.width / 2, src.height / 2)
    TAPS.each do |dx, dy, op|
      dst.stretch_blt(dst.rect, src, Rect.new(dx, dy, src.width - 1, src.height - 1), op)
    end
    src.dispose
    dst
  end

  # smooth shrink of bmp to dw x dh (bmp itself is left alone)
  def self.shrink(bmp, dw, dh)
    work = bmp
    while work.width >= dw * 2 && work.height >= dh * 2
      nxt = half_keep(work)
      work.dispose unless work.equal?(bmp)
      work = nxt
    end
    dst = Bitmap.new(dw, dh)
    TAPS.each do |dx, dy, op|
      dst.stretch_blt(dst.rect, work, Rect.new(dx, dy, work.width - 1, work.height - 1), op)
    end
    work.dispose unless work.equal?(bmp)
    dst
  end

  def self.half_keep(src)
    dst = Bitmap.new(src.width / 2, src.height / 2)
    TAPS.each do |dx, dy, op|
      dst.stretch_blt(dst.rect, src, Rect.new(dx, dy, src.width - 1, src.height - 1), op)
    end
    dst
  end

  # The whole picture, shrunk to fit the 96x96 face cell (nothing cut off);
  # a picture that isn't square gets see-through bands.
  def self.face(bmp)
    w, h = bmp.width, bmp.height
    return nil if face_sheet?(w, h)
    side = [w, h].max
    x = (w - side) / 2
    y = (h - side) / 2
    size = 96
    size *= 2 while size < side
    k = size.to_f / side
    work = Bitmap.new(size, size)
    work.stretch_blt(Rect.new((-x * k).round, (-y * k).round, (w * k).round, (h * k).round), bmp, bmp.rect)
    work = half(work) while work.width > 96
    sheet = Bitmap.new(384, 192)
    sheet.blt(0, 0, work, work.rect)
    work.dispose
    @last_map = [x, y, side]
    sheet
  end

  # where the last face / picture came from in its file (for MoeHiRes)
  def self.last_map
    @last_map
  end
  FACE_CROP = {}

  def self.remember(path, fitted)
    file = MoePictureOverride.resolve(path)
    return unless file.start_with?(MoePictureOverride::DIR)
    m = @last_map
    if path =~ /graphics\/faces\//i
      FACE_CROP[file] = m
      fitted.instance_variable_set(:@moe_face_file, file)
    else
      offx, offy, sc = m
      fitted.instance_variable_set(:@moe_hi, [file, -offx / sc, -offy / sc, sc])
    end
  rescue
    nil
  end

  # Battle cut-ins of Cecil (her stands and stage cut-ins ct_Hruka): the
  # see-through edges cut off, then enlarged to fill the whole 640x480 screen;
  # what sticks out is cut, the top (her face) kept, sideways the middle.
  # also two of the cut-ins kept as they are (Cecil's own pictures in their place)
  CUTIN = /\A(stand\d+(-nude)?|ct_Hruka\d*|80_ruka_st21|iv_rukab3|face-ero\d*|BF-(\d+|D))\z/i

  def self.cutin?(path)
    File.basename(path.to_s) =~ CUTIN ? true : false
  end

  # Cecil's face-ero pictures (defeat / story H scenes): in the space above
  # the message window (4 lines), not the whole screen, so the lines never sit
  # on them
  ERO = /\Aface-ero\d*\z/i
  MESSAGE_H = 120

  # face-ero: whole, as large as the space above the message window lets it,
  # centred sideways (the screen is black around it)
  def self.ero_fit(bmp)
    part = defined?(MoeStand) ? MoeStand.trim(bmp) : bmp.rect
    tw = SCREEN_W
    th = SCREEN_H - MESSAGE_H
    sc = [tw.to_f / part.width, th.to_f / part.height].min
    dw = [(part.width * sc).round, 1].max
    dh = [(part.height * sc).round, 1].max
    piece = Bitmap.new(part.width, part.height)
    piece.blt(0, 0, bmp, part)
    small = sc < 1.0 ? shrink(piece, dw, dh) : Bitmap.new(dw, dh)
    small.stretch_blt(small.rect, piece, piece.rect) if sc >= 1.0
    piece.dispose
    out = Bitmap.new(tw, th)
    ox = (tw - dw) / 2
    oy = (th - dh) / 2
    out.blt(ox, oy, small, small.rect)
    small.dispose
    @last_map = [ox - part.x * sc, oy - part.y * sc, sc]
    out
  end

  def self.cover(bmp, path = nil)
    return ero_fit(bmp) if path && File.basename(path.to_s) =~ ERO
    ero = false
    tw = SCREEN_W
    th = ero ? SCREEN_H - MESSAGE_H : SCREEN_H
    part = defined?(MoeStand) ? MoeStand.trim(bmp) : bmp.rect
    sc = [tw.to_f / part.width, th.to_f / part.height].max
    cw = tw / sc; ch = th / sc          # the part of the file shown
    cx = part.x + (part.width - cw) / 2.0
    cy = ero ? part.y + (part.height - ch) / 2.0 : part.y
    piece = Bitmap.new([cw.ceil, 1].max, [ch.ceil, 1].max)
    piece.blt(0, 0, bmp, Rect.new(cx.floor, cy.floor, cw.ceil, ch.ceil))
    out = sc < 1.0 ? shrink(piece, tw, th) : Bitmap.new(tw, th)
    out.stretch_blt(out.rect, piece, piece.rect) if sc >= 1.0
    piece.dispose
    @last_map = [-cx.floor * sc, -cy.floor * sc, sc]
    out
  end

  def self.picture(bmp)
    w, h = bmp.width, bmp.height
    return nil if w <= SCREEN_W && h <= SCREEN_H
    scale = [SCREEN_W.to_f / w, SCREEN_H.to_f / h].min
    dw = (w * scale).round
    dh = (h * scale).round
    small = shrink(bmp, dw, dh)
    canvas = Bitmap.new(SCREEN_W, SCREEN_H)
    canvas.blt((SCREEN_W - dw) / 2, (SCREEN_H - dh) / 2, small, small.rect)
    small.dispose
    @last_map = [(SCREEN_W - dw) / 2, (SCREEN_H - dh) / 2, scale]
    canvas
  end
end

module Cache
  class << self
    alias moe_fit_normal_bitmap normal_bitmap
    def normal_bitmap(path)
      # the game's own load stays outside the rescue below: if it fails, the
      # game gets its own error as before, never an empty (nil) picture
      bmp = moe_fit_normal_bitmap(path)
      moe_fit_loaded(path, bmp)
    end

    def moe_fit_loaded(path, bmp)
      return bmp unless bmp.is_a?(Bitmap)
      # already fitted (the cache hands the same picture out every frame):
      # fitting it again would shrink the fitted copy and lose its file's map
      return bmp if bmp.instance_variable_get(:@moe_fitted)
      p = path.to_s
      fitted =
        if p =~ /graphics\/faces\/face\d+(-nude)?\z/i
          MoeFit.face(bmp)
        elsif p =~ /\Agraphics\/pictures\//i &&
              MoePictureOverride.resolve(p).start_with?(MoePictureOverride::DIR)
          MoeFit.cutin?(p) ? MoeFit.cover(bmp, p) : MoeFit.picture(bmp)
        end
      return bmp unless fitted
      fitted.instance_variable_set(:@moe_fitted, true)
      MoeFit.remember(p, fitted)
      bmp.dispose
      @cache[path] = fitted
      fitted
    rescue
      bmp
    end
  end
end

#==============================================================================
# When this mod loads late (the Mod Framework loads mods only as a save is
# loaded or a new game starts), the game may already hold originals of
# pictures this mod replaces in its picture cache. Forget those entries
# (without freeing them, in case something still shows them) so the next use
# loads the Patch/Cecil/Pictures file.
#==============================================================================
module MoeLateLoad
  def self.purge_cache
    cache = Cache.instance_variable_get(:@cache)
    return 0 unless cache.is_a?(Hash)
    stale = cache.keys.select do |key|
      p = key.is_a?(Array) ? key[0] : key
      p.is_a?(String) && p =~ /\Agraphics\/(pictures|faces|characters|titles1)\//i &&
        MoePictureOverride.resolve(p) != p
    end
    stale.each { |key| cache.delete(key) }
    stale.size
  rescue
    0
  end
end
MoeLateLoad.purge_cache

#==============================================================================
# Hakuto Luka unlock condition change
#   Original: the "Hakuto style" wardrobe (Pocket Castle, map 228 event 95)
#             appears after the first ending (variable 912 >= 1).
#   Changed : it appears once the Goddess Ilias (actor 29/30) has joined and
#             Alice's evil-god form (Alice (사신), persona 7) is unlocked
#             (switch 7034, the one the Pocket Castle's form change checks).
#             The ending condition no longer unlocks it.
#   Once unlocked, it stays unlocked for that save.
#==============================================================================
module MoeHakuto
  MAP_ID   = 228
  EVENT_ID = 95
  OLD_VAR  = 912
  ILIAS    = [29, 30]     # Ilias (goddess) / Chaos Ilias
  ALICE_EVIL_GOD_SW = 7034   # Alice can turn into her evil-god form

  def self.present?(ids)
    ids.any? { |i| $game_switches[NWConst::Sw::ADD_ACTOR_BASE + i] rescue false }
  end

  def self.unlocked?
    return true if $game_system.moe_hakuto_unlocked
    if present?(ILIAS) && ($game_switches[ALICE_EVIL_GOD_SW] rescue false)
      $game_system.moe_hakuto_unlocked = true
    end
    $game_system.moe_hakuto_unlocked == true
  end
end

class Game_System
  attr_accessor :moe_hakuto_unlocked
end

class Game_Event
  alias moe_hakuto_conditions_met? conditions_met?
  def conditions_met?(page)
    if @map_id == MoeHakuto::MAP_ID && @id == MoeHakuto::EVENT_ID
      c = page.condition
      if c.variable_valid && c.variable_id == MoeHakuto::OLD_VAR
        return true   # wardrobe is available from the start of the game
      end
    end
    moe_hakuto_conditions_met?(page)
  end
end

# Refresh Luka's face/graphic right after a persona (outfit) change
class Game_Party
  alias moe_visual_persona_change persona_change
  def persona_change(persona_id)
    moe_visual_persona_change(persona_id)
    begin
      CharacterVisualManager.update_visuals
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "hakuto.rb persona_change")
      nil
    end
  end
end

# If a spriteN / faceN file is not in Patch/Pictures, keep the graphic the
# actor already has (the original Luka, or the Character Creation hero).
class Game_Actor
  alias moe_sprite_set_graphic set_graphic
  def set_graphic(character_name, character_index, face_name, face_index)
    __moe_a = [character_name, character_index, face_name, face_index]
    begin
      if character_name.to_s =~ /\A\$sprite/ &&
         MoePictureOverride.resolve("Graphics/Characters/" + character_name) =~ /\AGraphics\//i
        character_name, character_index = self.character_name, self.character_index
      end
      if face_name.to_s =~ /\Aface\d/ &&
         MoePictureOverride.resolve("Graphics/Faces/" + face_name) =~ /\AGraphics\//i
        face_name, face_index = self.face_name, self.face_index
      end
      # dress persona (Luka disguised as a maid, final chapter San Ilia): Cecil's
      # maid sprite, sprite-pub, when it is there
      if id == 2 && character_name.to_s =~ /\A\$sprite\d/ && MoeLook.pub_sprite
        character_name, character_index = MoeLook.pub_sprite, 0
      end
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "hakuto.rb set_graphic")
      character_name, character_index, face_name, face_index = __moe_a
    end
    moe_sprite_set_graphic(character_name, character_index, face_name, face_index)
  end
end

#==============================================================================
# Wardrobe (Pocket Castle, map 228 event 95) - rebuilt menu
#   Always available. Hakuto style only after the unlock condition.
#   "Undress" uses face1-3-nude / sprite1-nude in the face1-3 stages.
#   face4 (sprite2), face5 (sprite3) and Hakuto (sprite4) are already undressed,
#   so they stay as they are.
#==============================================================================
class Game_System
  attr_accessor :moe_nude
end

module MoeWardrobe
  def self.c(code, indent, params)
    RPG::EventCommand.new(code, indent, params)
  end

  def self.build
    l = []
    if $game_switches[3263] || $game_switches[3264]
      l << c(101, 0, ["", 0, 0, 2])
      l << c(401, 0, ["의상 옷장이 있다……"])
      l << c(401, 0, ["하지만, 지금은 옷을 갈아입을 수 없는 것 같다!"])
      l << c(0, 0, [])
      return l
    end
    opts = [["평상복으로 갈아입는다", "MoeWardrobe.wear(:normal)"]]
    opts << ["하쿠토 스타일로 갈아입는다", "MoeWardrobe.wear(:hakuto)"] if MoeHakuto.unlocked?
    opts << ["여장한다", "MoeWardrobe.wear(:dress)"] if $game_switches[3463]
    opts << ["탈의한다", "MoeWardrobe.wear(:nude)"] unless face4_unlocked?
    opts << ["갈아입지 않는다", nil]
    l << c(101, 0, ["", 0, 0, 2])
    l << c(401, 0, ["의상 옷장이 있다……"])
    l << c(102, 0, [opts.map { |o| o[0] }, opts.size])
    opts.each_with_index do |o, i|
      l << c(402, 0, [i, o[0]])
      l << c(355, 1, [o[1]]) if o[1]
      l << c(0, 1, [])
    end
    l << c(404, 0, [])
    l << c(0, 0, [])
    l
  end

  # face4 stage reached at least once (Heaven/Hell ending seen, or Chaos route
  # past the Iliasville departure). From then on, no "undress" option.
  def self.face4_unlocked?
    $game_switches[7096] || $game_switches[7097] || $game_variables[1143] >= 21
  end

  def self.wear(kind)
    $game_system.moe_nude = (kind == :nude)
    $game_switches[3457] = (kind == :dress)
    if kind == :nude
      current = $game_actors[1] ? $game_actors[1].id : 1
      persona = current == 3 ? 3 : 1   # undress keeps Hakuto style, otherwise base
    else
      persona = { :hakuto => 3, :dress => 2 }[kind] || 1
    end
    $game_party.persona_change(persona)
    CharacterVisualManager.update_visuals
  end
end

module CharacterVisualManager
  class << self
    alias moe_nude_update_visuals update_visuals
    def update_visuals
      begin
        $game_system.moe_nude = false if $game_system && MoeWardrobe.face4_unlocked?
      rescue StandardError => __moe_e
        MoeGuard.log(__moe_e, "hakuto.rb update_visuals")
      end
      moe_nude_update_visuals
    end
  end
end

#==============================================================================
# Save headers: the list draws Cecil while this mod is loaded, and Luka's
# original walking graphic while it is not yet (the Mod Framework loads mods
# only after a save is picked), so the list never asks for a missing file.
#   :characters      - safe list (Main01_cip for Cecil's graphics)
#   :moe_characters  - the real list, used by load_header while this mod runs
#==============================================================================
if DataManager.respond_to?(:make_save_header) && DataManager.respond_to?(:load_header)
module DataManager
  class << self
    alias moe_header_make_save_header make_save_header
    def make_save_header
      header = moe_header_make_save_header
      moe_header_safe_make(header)
    end

    def moe_header_safe_make(header)
      if header.is_a?(Hash) && header[:characters].is_a?(Array)
        header[:moe_characters] = header[:characters]
        header[:characters] = header[:characters].map do |name, index|
          name.to_s =~ /\A[\$!]*sprite(\d+|-pub)/i ? ["Main01_cip", 0] : [name, index]
        end
      end
      header
    rescue
      header
    end

    alias moe_header_load_header load_header
    def load_header(index)
      header = moe_header_load_header(index)
      moe_header_safe_load(header)
    end

    def moe_header_safe_load(header)
      if header.is_a?(Hash) && header[:moe_characters].is_a?(Array)
        real = header[:moe_characters].map do |name, i|
          MoePictureOverride.resolve("Graphics/Characters/" + name.to_s) =~ /\AGraphics\//i && name.to_s =~ /sprite(\d|-pub)/i ? ["Main01_cip", 0] : [name, i]
        end
        header = header.merge(:characters => real)
      end
      header
    rescue
      header
    end
  end
end
end

#==============================================================================
# Luka in events: wherever the map shows Luka's walking graphic (Main01_cip,
# the first character; also as the player before the outfit is applied),
# Cecil's current walking graphic shows instead. Hakuto Luka (Main03_cip 7)
# shows Cecil's Hakuto sprite. Nothing changes without Cecil's files.
#==============================================================================
module MoeLook
  LUKA   = [["Main01_cip", 0]]
  HAKUTO = [["Main03_cip", 7]]
  HAKUTO_SPRITE = "$sprite4"
  MAID   = [["Main04_cip", 3]]   # Luka disguised as a maid (dress persona)
  PUB_SPRITE = "$sprite-pub"

  def self.pub_sprite
    MoePictureOverride.resolve("Graphics/Characters/" + PUB_SPRITE) !~ /\AGraphics\//i ? PUB_SPRITE : nil
  rescue
    nil
  end

  def self.cecil_sprite
    a = $game_actors && $game_actors[1]
    n = a && a.character_name.to_s
    n && n =~ /\A\$sprite(\d|-pub)/ ? n : nil
  rescue
    nil
  end

  # { graphic file => { index => :luka / :hakuto / :maid } }: asked for every
  # character on the map every frame, so other graphics leave at one lookup
  WATCH = {}
  LUKA.each   { |n, i| (WATCH[n] ||= {})[i] = :luka }
  HAKUTO.each { |n, i| (WATCH[n] ||= {})[i] = :hakuto }
  MAID.each   { |n, i| (WATCH[n] ||= {})[i] = :maid }

  def self.swap(name, index)
    w = WATCH[name]
    return nil unless w
    case w[index.to_i]
    when :luka
      s = cecil_sprite
      s ? [s, 0] : nil
    when :maid
      pub_sprite ? [PUB_SPRITE, 0] : nil
    when :hakuto
      MoePictureOverride.resolve("Graphics/Characters/" + HAKUTO_SPRITE) !~ /\AGraphics\//i ? [HAKUTO_SPRITE, 0] : nil
    end
  rescue
    nil
  end
end

if defined?(Game_CharacterBase) && Game_CharacterBase.method_defined?(:character_name)
class Game_CharacterBase
  alias moe_look_character_name character_name
  def character_name
    n = moe_look_character_name
    s = (MoeLook.swap(n, @character_index) rescue nil)
    s ? s[0] : n
  end

  alias moe_look_character_index character_index
  def character_index
    i = moe_look_character_index
    s = (MoeLook.swap(@character_name, i) rescue nil)
    s ? s[1] : i
  end
end
end

#==============================================================================
# Hakuto awakening scene (system only) -- no longer played: the wardrobe shows
# one line instead (MoeHakuto::NOTICE); the scene loader is kept for the intro
#   The scene script is Patch/Scenes/hakuto_awaken.txt (UTF-8 text).
#   It plays once, the first time the wardrobe is opened after the unlock
#   condition above is met. Lines and direction are written in that file.
#   If the file is missing, the wardrobe works normally without a scene.
#==============================================================================
module MoeScene
  FILE = MoeHome::ROOT + "Scenes/hakuto_awaken.txt"
  POS  = { "위" => 0, "top" => 0, "중간" => 1, "middle" => 1, "아래" => 2, "bottom" => 2 }

  def self.c(code, params)
    RPG::EventCommand.new(code, 0, params)
  end

  # path: a scene file, or (text = ...) the scene itself (built in)
  def self.load(path = FILE, done = "MoeHakuto.scene_done", text = nil)
    if text.nil?
      return nil unless File.file?(path)
      text = File.open(path, "rb") { |f| f.read }
    end
    text = text.dup.force_encoding("UTF-8")
    unless text.valid_encoding?
      # broken bytes (a file saved in another encoding, a cut copy): replaced
      # with "?" so the rest of the scene still plays
      text = text.encode("UTF-16BE", :invalid => :replace, :undef => :replace, :replace => "?").encode("UTF-8")
    end
    text = text[1..-1] if text[0] == "\uFEFF"
    list = []
    face = ""; face_i = 0; name = nil; pos = 2; buf = []
    pics = {}
    flush = lambda do
      unless buf.empty?
        list << c(101, [face, face_i, 0, pos])
        lines = buf.dup
        lines.unshift("【#{name}】") if name
        lines.each { |l| list << c(401, [l]) }
        buf.clear
      end
    end
    text.each_line do |raw|
      line = raw.chomp
      next if line.start_with?("#")
      if line.strip.empty?
        flush.call
        next
      end
      unless line.start_with?("@")
        buf << line
        next
      end
      flush.call
      a = line[1..-1].split(/\s+/)
      op = a.shift.to_s.downcase
      n = lambda { |i, d| a[i] ? a[i].to_i : d }
      case op
      when "face"
        if a[0].nil? || a[0] == "-"
          face = ""; face_i = 0
        else
          face = a[0]; face_i = n.call(1, 0)
        end
      when "name"
        name = (a[0].nil? || a[0] == "-") ? nil : a.join(" ")
      when "pos"
        pos = POS[a[0].to_s] || 2
      when "pic"
        num = n.call(0, 1); x = n.call(2, 0); y = n.call(3, 0)
        op_ = n.call(4, 255); org = a[5] == "가운데" || a[5] == "center" ? 1 : 0
        pics[num] = [org, x, y]
        list << c(231, [num, a[1].to_s, org, 0, x, y, 100, 100, op_, 0])
      when "picin"
        num = n.call(0, 1); dur = n.call(2, 30)
        pics[num] = [0, 0, 0]
        list << c(231, [num, a[1].to_s, 0, 0, 0, 0, 100, 100, 0, 0])
        list << c(232, [num, nil, 0, 0, 0, 0, 100, 100, 255, 0, dur, true])
      when "picout"
        num = n.call(0, 1); dur = n.call(1, 30)
        org, x, y = pics[num] || [0, 0, 0]
        list << c(232, [num, nil, org, 0, x, y, 100, 100, 0, 0, dur, true])
        list << c(235, [num])
      when "erase"
        list << c(235, [n.call(0, 1)])
      when "wait"
        list << c(230, [n.call(0, 60)])
      when "fadeout"
        list << c(221, [])
      when "fadein"
        list << c(222, [])
      when "shake"
        list << c(225, [n.call(0, 5), n.call(1, 5), n.call(2, 30), true])
      when "bgm"
        list << c(241, [RPG::BGM.new(a[0].to_s, n.call(1, 100), n.call(2, 100))])
      when "bgmstop"
        list << c(242, [n.call(0, 1)])
      when "se"
        list << c(250, [RPG::SE.new(a[0].to_s, n.call(1, 100), n.call(2, 100))])
      when "hakuto"
        list << c(121, [3457, 3457, 1])
        list << c(355, ["persona_change(3)"])
      when "glass"
        case a[0].to_s.downcase
        when "on"    then list << c(355, ["MoeGlass.start"])
        when "sweep" then list << c(355, ["MoeGlass.sweep"])
        when "off"   then list << c(355, ["MoeGlass.stop(#{n.call(1, 30)})"])
        end
      when "flash"
        list << c(224, [Color.new(255, 255, 255, 255), n.call(0, 30), true])
      when "script"
        list << c(355, [a.join(" ")])
      when "nude"
        # Cecil undressed for real (the wardrobe's "탈의한다")
        list << c(355, ["(MoeWardrobe.wear(:nude) rescue nil)"])
      end
    end
    flush.call
    list << c(355, [done]) if done
    list
  rescue => e
    puts "MoeScene load error: #{e.message}" if $TEST
    nil
  end
end

class Game_System
  attr_accessor :moe_hakuto_scene_done
end

module MoeHakuto
  # shown once, the first time the wardrobe is opened after the unlock
  NOTICE = "하쿠토 스타일로 갈아입을 수 있게 되었다."

  def self.notice
    [RPG::EventCommand.new(101, 0, ["", 0, 0, 2]),
     RPG::EventCommand.new(401, 0, [NOTICE]),
     RPG::EventCommand.new(355, 0, ["MoeHakuto.scene_done"])]
  end

  def self.scene_done
    $game_system.moe_hakuto_scene_done = true
  end

  def self.scene_ready?
    $game_map.map_id == MAP_ID && unlocked? &&
      !$game_system.moe_hakuto_scene_done &&
      !$game_switches[3263] && !$game_switches[3264]   # not while carrying Remina / Constanze
  end
end

class Game_Interpreter
  alias moe_scene_setup setup
  def setup(list, event_id = 0)
    __moe_a = [list, event_id]
    begin
      if event_id == MoeHakuto::EVENT_ID && list && $game_map.map_id == MoeHakuto::MAP_ID
        list = MoeWardrobe.build
        if MoeHakuto.scene_ready?
          list = MoeHakuto.notice + list   # one line in place of the awakening scene
        end
      end
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "scene.rb setup")
      list, event_id = __moe_a
    end
    moe_scene_setup(list, event_id)
  end
end

#==============================================================================
# Glass shimmer effect (drawn by code, no image files needed)
#   @glass on     : faint window-pane tint, twinkles, a glint sweeping across
#   @glass sweep  : one extra bright glint
#   @glass off N  : fade the effect out over N frames
#==============================================================================
class MoeGlassFX
  def initialize
    @w = Graphics.width
    @h = Graphics.height
    @vp = Viewport.new(0, 0, @w, @h)
    @vp.z = 150
    @frame = 0
    @fade = 0       # 0..255 overall strength
    @fade_to = 255
    @fade_speed = 255 / 30.0
    create_pane
    create_band
    @star_bmp = make_star
    @stars = []
  end

  def create_pane
    b = Bitmap.new(@w, @h)
    b.fill_rect(b.rect, Color.new(190, 225, 255, 28))
    line = Color.new(255, 255, 255, 60)
    b.fill_rect(@w / 2 - 3, 0, 6, @h, line)
    b.fill_rect(0, @h / 2 - 3, @w, 6, line)
    b.fill_rect(0, 0, @w, 8, line); b.fill_rect(0, @h - 8, @w, 8, line)
    b.fill_rect(0, 0, 8, @h, line); b.fill_rect(@w - 8, 0, 8, @h, line)
    @pane = Sprite.new(@vp)
    @pane.bitmap = b
    @pane.opacity = 0
  end

  def create_band
    len = Math.sqrt(@w * @w + @h * @h).to_i + 40
    b = Bitmap.new(140, len)
    c0 = Color.new(255, 255, 255, 0)
    c1 = Color.new(255, 255, 255, 170)
    b.gradient_fill_rect(0, 0, 60, len, c0, c1)
    b.gradient_fill_rect(60, 0, 20, len, c1, c1)
    b.gradient_fill_rect(80, 0, 60, len, c1, c0)
    @band = Sprite.new(@vp)
    @band.bitmap = b
    @band.ox = 70
    @band.oy = len / 2
    @band.y = @h / 2
    @band.angle = -25
    @band.blend_type = 1
    @band.x = -400
    @sweep = nil
  end

  def make_star
    s = 25; m = s / 2
    b = Bitmap.new(s, s)
    (0..m).each do |i|
      a = 255 * (m - i) / m
      col = Color.new(255, 255, 255, a)
      b.fill_rect(m + i, m, 1, 1, col); b.fill_rect(m - i, m, 1, 1, col)
      b.fill_rect(m, m + i, 1, 1, col); b.fill_rect(m, m - i, 1, 1, col)
      if i < m / 2
        d = Color.new(255, 255, 255, a / 2)
        b.fill_rect(m + i, m + i, 1, 1, d); b.fill_rect(m - i, m - i, 1, 1, d)
        b.fill_rect(m + i, m - i, 1, 1, d); b.fill_rect(m - i, m + i, 1, 1, d)
      end
    end
    b.fill_rect(m - 1, m - 1, 3, 3, Color.new(255, 255, 255, 255))
    b
  end

  def sweep(frames = 50)
    @sweep = [0, frames]
  end

  def fade_out(frames)
    @fade_to = 0
    @fade_speed = 255.0 / [frames, 1].max
  end

  def done?
    @fade_to == 0 && @fade <= 0
  end

  def update
    @frame += 1
    if @fade < @fade_to
      @fade = [@fade + @fade_speed, @fade_to].min
    elsif @fade > @fade_to
      @fade = [@fade - @fade_speed, @fade_to].max
    end
    @pane.opacity = @fade.to_i
    sweep if @sweep.nil? && @fade_to > 0 && @frame % 150 == 20
    if @sweep
      t, total = @sweep
      @band.x = -200 + (@w + 400) * t / total
      @band.opacity = @fade.to_i
      @sweep[0] += 1
      if @sweep[0] > total
        @sweep = nil
        @band.x = -400
      end
    end
    if @fade_to > 0 && rand(6) == 0
      sp = Sprite.new(@vp)
      sp.bitmap = @star_bmp
      sp.ox = sp.oy = @star_bmp.width / 2
      sp.x = rand(@w); sp.y = rand(@h)
      sp.blend_type = 1
      sp.zoom_x = sp.zoom_y = 0.2
      @stars << [sp, 0, 30 + rand(30), 0.6 + rand * 0.9]
    end
    @stars.each do |st|
      sp, t, life, size = st
      k = Math.sin(Math::PI * t / life)
      sp.zoom_x = sp.zoom_y = 0.2 + size * k
      sp.opacity = (255 * k * @fade / 255.0).to_i
      st[1] += 1
    end
    @stars.reject! do |st|
      if st[1] > st[2]
        st[0].dispose
        true
      end
    end
  end

  def dispose
    @stars.each { |st| st[0].dispose }
    @stars.clear
    [@pane, @band].each { |sp| sp.bitmap.dispose; sp.dispose }
    @star_bmp.dispose
    @vp.dispose
  end
end

module MoeGlass
  def self.start
    @fx ||= MoeGlassFX.new
  end

  def self.sweep
    start.sweep
  end

  def self.stop(frames = 30)
    @fx.fade_out(frames) if @fx
  end

  def self.update
    return unless @fx
    @fx.update
    dispose if @fx.done?
  end

  def self.dispose
    @fx.dispose if @fx
    @fx = nil
  end
end

class Spriteset_Map
  alias moe_glass_update update
  def update
    moe_glass_update
    begin
      MoeGlass.update
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "scene.rb update")
      nil
    end
  end

  alias moe_glass_dispose dispose
  def dispose
    begin
      MoeGlass.dispose
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "scene.rb dispose")
    end
    moe_glass_dispose
  end
end

#==============================================================================
# Intro: plays Patch/Scenes/intro.txt once at the very start of a new game
#   (opening map 545, inserted right before the opening's first background)
#==============================================================================
class Game_System
  attr_accessor :moe_intro_done
end

module MoeIntro
  MAP_ID   = 545
  EVENT_ID = 1
  FILE     = MoeHome::ROOT + "Scenes/intro.txt"
  # built in: used when Scenes/intro.txt is not there (the file, if there, wins)
  TEXT = <<'MOE_INTRO'
@wait 30
@glass on
@wait 60
@face -
@name -
……어딘가에서, 유리창이 빛을 머금듯 반짝였다.

창 너머에 비친 것은, 보랏빛 머리의 소년――
「용사」를 꿈꾸는, 루카라는 이름의 소년의 모습.

@glass sweep
@wait 40
하지만 그 모습이, 물결치듯 일렁이며 흐려져 간다.

@flash 40
@wait 20
유리창 위에 새로운 모습이 겹쳐진다.
소년의 윤곽을 덮어씌우듯, 한 소녀의 모습이――

@face ruka_fc1 0
@name 세실
……이게, 나?

@face -
@name -
루카의 이야기는, 이제 그녀의 이야기가 된다.
그녀의 이름은――세실.

@glass sweep
@wait 30
하지만 그녀는, 유리창에 비친 거울상.
이 세계에 완전히 녹아들지 못한 채,
어딘가 어긋난 윤곽으로 서 있다.

그리고 본래의 세계――루카와는 달리,
그녀의 몸속에는 「검은 소녀」의 피가
희미하게 섞여 흐르고 있었다.

@glass sweep
@wait 60
@glass off 60
@wait 60
MOE_INTRO

  def self.done
    $game_system.moe_intro_done = true
  end

  def self.insert(list)
    intro = !$game_system.moe_intro_done
    ask = defined?(MoeDefeatScene) && !$game_system.moe_defeat_asked
    return list unless intro || ask
    # only the opening event's own list: a common event it calls (the
    # difficulty choice) is set up with the same event id, and got the scene
    # too, so it played twice
    i = list.index { |cmd| cmd.code == 231 && cmd.parameters[1] == "bg001" }
    return list unless i
    add = []
    if intro
      scene = MoeScene.load(FILE, "MoeIntro.done") || MoeScene.load(FILE, "MoeIntro.done", TEXT)
      add.concat(scene) if scene
    end
    # then the defeat scene question (recommending 보지 않기)
    add.concat(MoeDefeatScene.question) if ask
    return list if add.empty?
    list[0...i] + add + list[i..-1]
  end
end

class Game_Interpreter
  alias moe_intro_setup setup
  def setup(list, event_id = 0)
    __moe_a = [list, event_id]
    begin
      if list && event_id == MoeIntro::EVENT_ID && $game_map.map_id == MoeIntro::MAP_ID
        list = MoeIntro.insert(list)
      end
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "scene.rb setup")
      list, event_id = __moe_a
    end
    moe_intro_setup(list, event_id)
  end
end

#==============================================================================
# The first visit to the Pocket Castle (map 126, event 1): a scene of Cecil's
# blood at its end, before the event turns itself off (switch 2013 off)
#   Alice's route : Patch/Cecil/Scenes/alice_blood.txt
#   Ilias's route : Patch/Cecil/Scenes/ilias_blood.txt (the page where Ilias
#                   speaks, iriasu_fc faces)
# The event plays once in the game, so the scene does too. No file: nothing.
#==============================================================================
module MoeBloodScene
  MAP_ID   = 126
  EVENT_ID = 1
  OFF      = [2013, 2013, 1]   # the event's last step: its own switch off
  ALICE    = MoeHome::ROOT + "Scenes/alice_blood.txt"
  ILIAS    = MoeHome::ROOT + "Scenes/ilias_blood.txt"

  def self.insert(list)
    i = list.rindex { |cmd| cmd.code == 121 && cmd.parameters == OFF }
    return list unless i
    ilias = list.any? { |cmd| cmd.code == 101 && cmd.parameters[0].to_s =~ /\Airiasu_fc/i }
    scene = MoeScene.load(ilias ? ILIAS : ALICE, nil)
    return list unless scene && !scene.empty?
    list[0...i] + scene + list[i..-1]
  rescue
    list
  end
end

class Game_Interpreter
  alias moe_blood_setup setup
  def setup(list, event_id = 0)
    __moe_a = [list, event_id]
    begin
      if list && event_id == MoeBloodScene::EVENT_ID && $game_map && $game_map.map_id == MoeBloodScene::MAP_ID
        list = MoeBloodScene.insert(list)
      end
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "scene.rb setup")
      list, event_id = __moe_a
    end
    moe_blood_setup(list, event_id)
  end
end

#==============================================================================
# The Great Decision (map 430 Alice's side / 431 Ilias's side, event 1): her
# talk with Cecil right after "이렇게, 나는 결단했다." and before the enemies
# come. Patch/Cecil/Scenes/great_choice_alice.txt / great_choice_ilias.txt
#==============================================================================
module MoeChoiceScene
  EVENT_ID = 1
  FILES  = { 430 => "great_choice_alice.txt", 431 => "great_choice_ilias.txt" }
  ANCHOR = "편에 서게 된 것이다"   # "…편에 서게 된 것이다――", the line after 결단했다

  def self.insert(map_id, list)
    name = FILES[map_id]
    return list unless name
    i = list.index { |cmd| cmd.code == 401 && cmd.parameters[0].to_s.include?(ANCHOR) }
    return list unless i && list[i].indent == 0
    scene = MoeScene.load(MoeHome::ROOT + "Scenes/" + name, nil)
    return list unless scene && !scene.empty?
    list[0..i] + scene + list[(i + 1)..-1]
  rescue
    list
  end
end

class Game_Interpreter
  alias moe_choice_setup setup
  def setup(list, event_id = 0)
    __moe_a = [list, event_id]
    begin
      if list && event_id == MoeChoiceScene::EVENT_ID && $game_map && MoeChoiceScene::FILES.key?($game_map.map_id)
        list = MoeChoiceScene.insert($game_map.map_id, list)
      end
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "scene.rb setup")
      list, event_id = __moe_a
    end
    moe_choice_setup(list, event_id)
  end
end

#==============================================================================
# Luka -> Cecil (display only; game data and name checks are untouched)
#   Changes "루카" in messages, choices, help/battle text, menus and status.
#   Not changed: 루카스 / 이데아·루카스, 루카·도플 etc. (루카·...), 하루카.
#   Particles after the name are fixed (루카는 -> 세실은, 루카가 -> 세실이 ...).
#   Gendered forms attached to the name: 루카 군 -> 세실 양, 루카 오빠 -> 세실 언니.
#==============================================================================
module MoeName
  NAME = "세실"
  JOSA = [
    ["라는", "이라는"], ["라면", "이라면"], ["라고", "이라고"], ["라서", "이라서"],
    ["니까", "이니까"], ["지만", "이지만"], ["예요", "이에요"], ["잖", "이잖"],
    ["랑", "이랑"], ["였", "이었"], ["야", "아"], ["여", "이여"],
    ["는", "은"], ["가", "이"], ["를", "을"], ["와", "과"], ["다", "이다"],
  ]
  MAP = Hash[JOSA]
  RE = Regexp.new("(?<![가-힣])루카(?![스·])( ?군| ?오빠|" + JOSA.map { |j| j[0] }.join("|") + ")?")

  # Strings from other mods may be binary (ASCII-8BIT); never compare those
  # directly with UTF-8 text, it raises an encoding error in the game.
  def self.utf8(s)
    return s if s.encoding.name == "UTF-8"
    u = s.dup.force_encoding("UTF-8")
    u.valid_encoding? ? u : nil
  end

  def self.convert(s)
    return s unless s.is_a?(String)
    u = utf8(s)
    return s unless u && u.include?("루카")
    u.gsub(RE) do
      x = $1
      if x.nil?
        NAME
      elsif x =~ /\A( ?)군\z/
        NAME + $1 + "양"
      elsif x =~ /\A( ?)오빠\z/
        NAME + $1 + "언니"
      else
        NAME + MAP[x]
      end
    end
  rescue
    s
  end
end

class Window_Base
  alias moe_name_convert_escape_characters convert_escape_characters
  def convert_escape_characters(text)
    moe_name_convert_escape_characters((MoeName.convert(text.to_s) rescue text))
  end

  alias moe_name_actor_name actor_name
  def actor_name(n)
    v = moe_name_actor_name(n)
    (MoeName.convert(v) rescue v)
  end

  alias moe_name_party_member_name party_member_name
  def party_member_name(n)
    v = moe_name_party_member_name(n)
    (MoeName.convert(v) rescue v)
  end
end

class Bitmap
  alias moe_name_draw_text draw_text
  def draw_text(*args)
    __moe_a = [args]
    begin
      i = args[0].is_a?(Rect) ? 1 : 4
      args[i] = MoeName.convert(args[i]) if args[i].is_a?(String)
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "name.rb draw_text")
      args = __moe_a[0]
    end
    moe_name_draw_text(*args)
  end
end

#==============================================================================
# Cecil may learn skills marked <習得不可> (pleasure-type etc.)
#   The game bars them for the actors in NWConst::Actor::NOT_LEARN_ACTORS,
#   which includes Luka's personas 1-4. Only those four are removed;
#   other male characters keep the restriction.
#==============================================================================
module NWConst::Actor
  NOT_LEARN_ACTORS.delete_if { |id| [1, 2, 3, 4].include?(id) }
end
#==============================================================================
# The library (도감): a page of her own for Cecil (actors 1-4, Luka's forms)
# with a description. The game's ally pages have none (stats, fixed ability);
# this adds a third page, "해설", after them. Change the text here.
#==============================================================================
module MoeLibraryCecil
  ACTORS = [1, 2, 3, 4]
  TEXT = [
    "본래 이 자리에 서 있어야 했던 것은 견습 용사 루카",
    "였다. 그러나 모종의 이유로 그 존재는 대체되었고,",
    "지금은 소녀 검사 세실이 그 운명을 이어받고 있다.",
    "",
    "루카와 같은 길을 걷고 같은 검을 휘두르지만, 그 모",
    "습은 어딘가 어긋난 거울상과도 같다. 이 세계에 완",
    "전히 녹아들지 못한 윤곽은, 그녀가 본래 있어야 할",
    "존재가 아님을 말없이 드러낸다.",
    "",
    "그 몸에서는 마성이 짙게 느껴진다. 핏속 깊은 곳에",
    "흐르는 무언가가 때때로 마물들의 시선을 끌어당기는",
    "듯하다. 본인은 개의치 않고 웃어넘기지만, 그 웃음",
    "뒤에 무엇이 잠들어 있는지는 아직 아무도 모른다.",
  ]
end

if defined?(Window_Library_RightMain) && Window_Library_RightMain.method_defined?(:draw_contents_actor) &&
   Window_Library_RightMain.method_defined?(:draw_common_page)
class Window_Library_RightMain
  alias moe_lib_draw_contents_actor draw_contents_actor
  def draw_contents_actor
    actor = $data_actors[@ext % 10000] rescue nil
    return moe_lib_draw_contents_actor unless actor && MoeLibraryCecil::ACTORS.include?(actor.id)
    @page = 0 if @page.to_i >= 3
    @moe_lib_pages = 3
    if @page < 2
      moe_lib_draw_contents_actor
      @page_max = 3
      return
    end
    @page_max = 3
    draw_actor_image(actor)
    draw_common_page(@page_max)
    rect = standard_rect
    rect.y = draw_common_id(actor)
    moe_lib_draw_cecil_text(rect.y)
    draw_actor_illustrator(actor)
  end

  # the game's page count for her pages ("page 1/2") counts this one too
  alias moe_lib_draw_common_page draw_common_page
  def draw_common_page(page_max = 1)
    __moe_a = [page_max]
    begin
      pm = @moe_lib_pages || page_max
      @moe_lib_pages = nil
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "library.rb draw_common_page")
      page_max = __moe_a[0]
    end
    moe_lib_draw_common_page(pm)
  end

  def moe_lib_draw_cecil_text(y)
    rect = standard_rect(y)
    reset_font_settings
    change_color(system_color)
    draw_text(rect, "해설")
    change_color(normal_color)
    MoeLibraryCecil::TEXT.each do |t|
      rect.y += rect.height
      break if rect.y + rect.height > contents.height - 20
      draw_text(rect, t)
    end
  end
end
end

#==============================================================================
# Cecil skill lines: Luka's battle lines with masculine endings -> feminine
#   (chant-style lines are left as they are). Names are changed by MoeName.
#==============================================================================
module MoeCecilWords
  MAP = {
    "【루카】\n간다…… 테얏!" =>
      "【루카】\n갈게…… 테얏!",
    "【루카】\n되받아치기다…… 테얏!" =>
      "【루카】\n되받아치기야…… 테얏!",
    "【루카】\n바람처럼…… 찌른다!" =>
      "【루카】\n바람처럼…… 찌를게!",
    "【루카】\n각오는 됐다, 양날의 검!" =>
      "【루카】\n각오는 됐어, 양날의 검!",
    "【루카】\n매처럼…… 겹쳐 벤다!" =>
      "【루카】\n매처럼…… 겹쳐 벨게!",
    "【루카】\n간다, 용을 베는 일격!" =>
      "【루카】\n갈게, 용을 베는 일격!",
    "【루카】\n어둠의 파동으로 베어버린다! 메기도 칼리번!" =>
      "【루카】\n어둠의 파동으로 베어버릴게! 메기도 칼리번!",
    "【루카】\n간다, 정의의 레이피어! 하앗!" =>
      "【루카】\n갈게, 정의의 레이피어! 하앗!",
    "【루카】\n잠들게 해주마…… 칼등치기!" =>
      "【루카】\n잠들게 해줄게…… 칼등치기!",
    "【루카】\n겹쳐 새긴다, 삼연참!" =>
      "【루카】\n겹쳐 새길게, 삼연참!",
    "【루카】\n일도 아래 끊는다! 거합 베기!" =>
      "【루카】\n일도 아래 끊어낼게! 거합 베기!",
    "【루카】\n모든 것을 꿰뚫는다! 아돌!" =>
      "【루카】\n모든 걸 꿰뚫을게! 아돌!",
    "【루카】\n그 혼을 멸한다…… 핫!" =>
      "【루카】\n그 혼을 멸해줄게…… 핫!",
    "【루카】\n자…… 베어버리겠다!" =>
      "【루카】\n자…… 베어버릴게!",
    "【루카】\n기력 차지다…… 하앗!" =>
      "【루카】\n기력 차지야…… 하앗!",
    "【루카】\n간다, 소니아에게 물려받은 곤봉 솜씨!" =>
      "【루카】\n갈게, 소니아에게 물려받은 곤봉 솜씨!",
    "【루카】\n이것이, 궁극의 종언이다……!" =>
      "【루카】\n이게, 궁극의 종언이야……!",
    "【루카】\n이것도, 낫의 힘이다……!" =>
      "【루카】\n이것도, 낫의 힘이야……!",
    "【루카】\n그 마음, 저격한다!\n큐피드 애로우!" =>
      "【루카】\n그 마음, 저격할게!\n큐피드 애로우!",
    "【루카】\n정의의 채찍으로, 어둠을 튕겨낸다!" =>
      "【루카】\n정의의 채찍으로, 어둠을 튕겨낼게!",
    "【루카】\n부메랑이다! 테잇!" =>
      "【루카】\n부메랑이야! 테잇!",
    "【루카】\n오오옷! 간다앗!" =>
      "【루카】\n야아앗! 갈게에!",
    "【루카】\n조준하고…… 꿰뚫는다!" =>
      "【루카】\n조준하고…… 꿰뚫을게!",
    "【루카】\n간다, 도탄의 폭풍우……!" =>
      "【루카】\n갈게, 도탄의 폭풍우……!",
    "【루카】\n치유의 탄환이다!" =>
      "【루카】\n치유의 탄환이야!",
    "【루카】\n간다, 하아앗!" =>
      "【루카】\n갈게, 하아앗!",
    "【루카】\n칼날과 주먹이다, Mix Gaze!" =>
      "【루카】\n칼날과 주먹이야, Mix Gaze!",
    "【루카】\n칼날의 지옥을 보거라……암드 인페르노!" =>
      "【루카】\n칼날의 지옥을 보여줄게……암드 인페르노!",
    "【루카】\n양손에 칼날, 마구 벤다!" =>
      "【루카】\n양손에 칼날, 마구 벨게!",
    "【루카】\n잡았다! 뛰어 무릎차기!" =>
      "【루카】\n잡았어! 뛰어 무릎차기!",
    "【루카】\n차서 날린다, 돌려차기!" =>
      "【루카】\n차서 날려줄게, 돌려차기!",
    "【루카】\n보였다! 비공!" =>
      "【루카】\n보였어! 비공!",
    "【루카】\n한 방에 부순다……아토믹 임팩트!" =>
      "【루카】\n한 방에 부숴줄게……아토믹 임팩트!",
    "【루카】\n잡았다…… 아테미 광장!" =>
      "【루카】\n잡았어…… 아테미 광장!",
    "【루카】\n수라의 주먹, 마구 친다! 테얏!!" =>
      "【루카】\n수라의 주먹, 마구 칠게! 테얏!!",
    "【루카】\n치유의 마법이다…… 에잇!" =>
      "【루카】\n치유의 마법이야…… 에잇!",
    "【루카】\n놀이 시간이다……원더랜드 나이트메어!" =>
      "【루카】\n놀이 시간이야……원더랜드 나이트메어!",
    "【루카】\n세계를 정화하는 홍수다……!" =>
      "【루카】\n세계를 정화하는 홍수야……!",
    "【루카】\n이것이 궁극의 대축복이다……!" =>
      "【루카】\n이게 궁극의 대축복이야……!",
    "【루카】\n목숨을 바쳐, 어둠을 물리친다!" =>
      "【루카】\n목숨을 바쳐, 어둠을 물리칠게!",
    "【루카】\n이 세계를 파괴한다……" =>
      "【루카】\n이 세계를 파괴할게……",
    "【루카】\n사악한 술법으로부터 동료를 지킨다!\n매직 배리어!" =>
      "【루카】\n사악한 술법으로부터 동료를 지킬게!\n매직 배리어!",
    "【루카】\n음양의 술법이다…… 야앗!" =>
      "【루카】\n음양의 술법이야…… 야앗!",
    "【루카】\n받아냈다!" =>
      "【루카】\n받아냈어!",
    "【루카】\n도적의 증표다!" =>
      "【루카】\n도적의 증표야!",
    "【루카】\n연막이다!" =>
      "【루카】\n연막이야!",
    "【루카】\n해적의 기술이다! 야앗!" =>
      "【루카】\n해적의 기술이야! 야앗!",
    "【루카】\n이것이 정의다! 하앗!" =>
      "【루카】\n이게 정의야! 하앗!",
    "【루카】\n이것이, 정의의 주먹이다!\n하아아아아아앗!!" =>
      "【루카】\n이게, 정의의 주먹이야!\n하아아아아아앗!!",
    "【루카】\n무한한 용기와 무진한 승리!\n정의를 관철한다…… 엑셀 디 엔드!" =>
      "【루카】\n무한한 용기와 무진한 승리!\n정의를 관철할 거야…… 엑셀 디 엔드!",
    "【루카】\n약자를 위해, 나는 싸운다!!\n이것이 정의의 증표…… 엑셀시오르!" =>
      "【루카】\n약자를 위해, 나는 싸울 거야!!\n이게 정의의 증표…… 엑셀시오르!",
    "【루카】\n아이템의 힘, 한계 이상으로 끌어낸다!" =>
      "【루카】\n아이템의 힘, 한계 이상으로 끌어낼게!",
    "【루카】\n코인으로 승부다, 지지 않아!" =>
      "【루카】\n코인으로 승부야, 지지 않아!",
    "【루카】\n자, 나와 어둠의 게임이다!" =>
      "【루카】\n자, 나와 어둠의 게임이야!",
    "【루카】\n나와 포커로 승부다!" =>
      "【루카】\n나와 포커로 승부야!",
    "【루카】\n계속 내 턴이다!" =>
      "【루카】\n계속 내 턴이야!",
    "【루카】\n자, 춤춘다!" =>
      "【루카】\n자, 춤출게!",
    "【루카】\n언령의 힘이다…… 자, 내 이야기를 들어……" =>
      "【루카】\n언령의 힘이야…… 자, 내 이야기를 들어……",
    "【루카】\n간다, 루카의 두근두근 실험실이다!" =>
      "【루카】\n가자, 루카의 두근두근 실험실이야!",
    "【루카】\n이것이, 마법책의 힘이다……!" =>
      "【루카】\n이게, 마법책의 힘이야……!",
    "【루카】\n마키나 작동…… 간다!" =>
      "【루카】\n마키나 작동…… 갈게!",
    "【루카】\n빔의 칼날로, 베어버린다!" =>
      "【루카】\n빔의 칼날로, 베어버릴게!",
    "【루카】\n간다! 메이드 체인지!" =>
      "【루카】\n갈게! 메이드 체인지!",
    "【루카】\n이것이, 왕의 검 기술이다!" =>
      "【루카】\n이게, 왕의 검 기술이야!",
    "【루카】\n이것이, 왕의 마법이다!" =>
      "【루카】\n이게, 왕의 마법이야!",
    "【루카】\n내 방식대로 간다……!\n불꽃의 검이다앗!" =>
      "【루카】\n내 방식대로 갈게……!\n불꽃의 검이야앗!",
    "【루카】\n용사의 칼날로, 사악함을 친다!" =>
      "【루카】\n용사의 칼날로, 사악함을 칠게!",
    "【루카】\n어둠을 물리친다! 플라즈마 브레이크!" =>
      "【루카】\n어둠을 물리칠게! 플라즈마 브레이크!",
    "【루카】\n빛을 끊는다! 섀도 브레이크!" =>
      "【루카】\n빛을 끊어낼게! 섀도 브레이크!",
    "【루카】\n4대 정령, 나에게 힘을……\n이걸로 끝이다! 쿼드러플 기가!!" =>
      "【루카】\n4대 정령, 나에게 힘을……\n이걸로 끝이야! 쿼드러플 기가!!",
    "【루카】\n이것이, 여신의 가호다!" =>
      "【루카】\n이게, 여신의 가호야!",
    "【루카】\n모두, 전력으로 간다!" =>
      "【루카】\n모두, 전력으로 가자!",
    "【루카】\n어떤 적이라도, 우리라면 이겨낼 수 있다!" =>
      "【루카】\n어떤 적이라도, 우리라면 이겨낼 수 있어!",
    "【루카】\n이 싸움에서 승리해서, 세계를 구하는 거다!" =>
      "【루카】\n이 싸움에서 승리해서, 세계를 구하는 거야!",
    "【루카】\n이 싸움, 반드시 이긴다!" =>
      "【루카】\n이 싸움, 반드시 이길 거야!",
    "【루카】\n용사의 이름 아래…… 모두, 간다!!" =>
      "【루카】\n용사의 이름 아래…… 모두, 가자!!",
    "【루카】\n투지를 짜내라…… 간다!" =>
      "【루카】\n투지를 짜내…… 가자!",
    "【루카】\n오늘 밤은 파티다!!" =>
      "【루카】\n오늘 밤은 파티야!!",
    "【루카】\n이것이, 나의 전력이다앗……!!" =>
      "【루카】\n이게, 나의 전력이야앗……!!",
    "【루카】\n이것이, 최후의 오의다앗……!" =>
      "【루카】\n이게, 최후의 오의야앗……!",
    "【루카】\n주먹에, 기를 집중한다……" =>
      "【루카】\n주먹에, 기를 집중할게……",
    "【루카】\n침착하게, 심호흡이다……" =>
      "【루카】\n침착하게, 심호흡이야……",
    "【루카】\n침착하게, 응급처치다……" =>
      "【루카】\n침착하게, 응급처치야……",
    "【루카】\n이것이, 나의 싸움 방식이다!" =>
      "【루카】\n이게, 나의 싸움 방식이야!",
    "【루카】\n간다……! 변~~신!!" =>
      "【루카】\n갈게……! 변~~신!!",
    "【루카】\n그 힘을 부순다!" =>
      "【루카】\n그 힘을 부숴줄게!",
    "【루카】\n그 힘을 부순다…… 하앗!" =>
      "【루카】\n그 힘을 부숴줄게…… 하앗!",
    "【루카】\n그 방어를 부순다…… 하앗!" =>
      "【루카】\n그 방어를 부숴줄게…… 하앗!",
    "【루카】\n그 마력을 부순다…… 하앗!" =>
      "【루카】\n그 마력을 부숴줄게…… 하앗!",
    "【루카】\n그 정신을 부순다…… 하앗!" =>
      "【루카】\n그 정신을 부숴줄게…… 하앗!",
    "【루카】\n그 속력을 부순다…… 하앗!" =>
      "【루카】\n그 속력을 부숴줄게…… 하앗!",
    "【루카】\n그 기능을 부순다…… 하앗!" =>
      "【루카】\n그 기능을 부숴줄게…… 하앗!",
    "【루카】\n오라의 힘이다!" =>
      "【루카】\n오라의 힘이야!",
    "【루카】\n이것이…… 요술이다!" =>
      "【루카】\n이게…… 요술이야!",
    "【루카】\n내가 지킨다……!" =>
      "【루카】\n내가 지킬게……!",
    "【루카】\n힘을 한 점에 집중한다……!" =>
      "【루카】\n힘을 한 점에 집중할게……!",
  }
  ACTORS = [1, 2, 3, 4]

  def self.apply
    words = NWConst::Actor::SKILL_WORDS
    ACTORS.each do |aid|
      next unless words[aid]
      words[aid].each_value do |h|
        next if h[:common]
        changed = false
        h.each do |k, v|
          next unless k.to_s =~ /\Aword_/ && v.is_a?(Array) && MAP[v[0]]
          v[0] = MAP[v[0]]
          changed = true
        end
        h.delete(:words) if changed
      end
    end
  end

  #--------------------------------------------------------------------------
  # Patch/Words/cecil_sealed_words.txt : lines for the formerly sealed skills
  #--------------------------------------------------------------------------
  FILE = MoeHome::ROOT + "Words/cecil_sealed_words.txt"
  CUTIN = "ct_Hruka"   # cut-in for ★ (pleasure) skills, Patch/Pictures/ct_Hruka.png

  def self.load_sealed
    return unless File.file?(FILE)
    text = File.open(FILE, "rb") { |f| f.read }
    text.force_encoding("UTF-8")
    text = text[1..-1] if text[0] == "\uFEFF"
    entries = {}
    cur = nil
    text.each_line do |raw|
      line = raw.chomp
      if line =~ /\A\[(\d+)\]\s*(★)?/
        cur = { :id => $1.to_i, :lines => [], :face => ["ruka_fc1", 0], :ct => ($2 ? CUTIN : nil) }
        entries[cur[:id]] = cur
      elsif cur && line =~ /\A>ct\s+(\S+)/
        cur[:ct] = ($1 == "-" ? nil : $1)
      elsif cur && line =~ /\A>face\s+(\S+)\s*(\d*)/
        cur[:face] = [$1, $2.to_i]
      elsif cur && line =~ /\A>\s?(.*)\z/
        t = $1.strip
        cur[:lines] << t unless t.empty?
      end
    end
    words = NWConst::Actor::SKILL_WORDS
    entries.each_value do |e|
      next if e[:lines].empty?
      h = {}
      if e[:ct]
        h[:ct_pic] = e[:ct]
        h[:ct_se] = "wind10"
        h[:ct_type] = :basic
      end
      e[:lines].each_with_index do |t, i|
        h["word_#{i + 1}".to_sym] = ["【루카】\n" + t.gsub(" / ", "\n"), e[:face][0], e[:face][1]]
      end
      ACTORS.each { |aid| words[aid][[e[:id]]] = h if words[aid] }
    end
  rescue => err
    p "MoeCecilWords: #{err.message}" if $TEST
  end
end
MoeCecilWords.apply
MoeCecilWords.load_sealed

#==============================================================================
# Cut-in for Cecil's lewd skills depends on her current sprite stage
#   sprite1 (and sprite1-nude) stage -> ct_Hruka1.png
#   sprite2 stage                    -> ct_Hruka2.png
#   sprite3 stage (face5)            -> ct_Hruka3.png
#   sprite4 / sprite5 (Hakuto, face7) -> ct_Hruka4.png
#   (falls back to ct_Hruka.png if the stage file is missing)
#==============================================================================
module MoeCecilCutin
  BASE = "ct_Hruka"
  BY_SPRITE = { 1 => "ct_Hruka1", 2 => "ct_Hruka2", 3 => "ct_Hruka3", 4 => "ct_Hruka4", 5 => "ct_Hruka4" }

  def self.stage_sprite
    conf = CharacterVisualManager::CONFIG[:graphics][1]
    return nil unless conf
    entry = conf[:conditions].find { |e| CharacterVisualManager.evaluate_condition(e[:condition]) }
    entry && entry[:graphic][0] =~ /sprite(\d+)/ ? $1.to_i : nil
  end

  def self.pic
    name = BY_SPRITE[stage_sprite]
    return BASE unless name
    MoePictureOverride.resolve("Graphics/Pictures/" + name) =~ /\AGraphics\//i ? BASE : name
  end
end

#==============================================================================
# Luka's own skill cut-ins (sword arts 80_ruka_st*, hero arts ct_ruka*,
# Logos Magia iv_rukab*) show Cecil's stand instead: standN / standN-nude
# by her face stage, the same picture the status screen shows. Without the
# stand file the original cut-in stays.
#==============================================================================
module MoeCecilCutin
  LUKA_CUTIN = /\A(80_ruka_st|ct_ruka|iv_rukab)/i
  # left as they are: the Patch pictures of these names are Cecil's own art
  KEEP = %w[80_ruka_st31b 80_ruka_st21 80_ruka_st99 iv_rukab3]

  def self.stand_for(actor)
    return nil unless defined?(MoeStand)
    f = MoeStand.cecil_file(actor)
    f && File.basename(f, ".png")
  rescue
    nil
  end
end

class Game_Battler
  alias moe_cecil_cutin cutin
  def cutin(skill_id)
    c = moe_cecil_cutin(skill_id)
    begin
      if actor? && [1, 2, 3, 4].include?(id)
        pic = c.instance_variable_get(:@pic_name).to_s
        if pic == MoeCecilCutin::BASE
          c.instance_variable_set(:@pic_name, MoeCecilCutin.pic)
        elsif pic =~ MoeCecilCutin::LUKA_CUTIN && !MoeCecilCutin::KEEP.include?(pic.downcase)
          stand = MoeCecilCutin.stand_for(self)
          c.instance_variable_set(:@pic_name, stand) if stand
        end
      end
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "cecil_words.rb cutin")
    end
    c
  end
end

#==============================================================================
# Monsters' lines before a skill (the game's skill lines, SKILL_WORDS) replaced
# from Patch/Cecil/Words/cecil_battle_words*.txt:
#   [3587@54] 누나의 역강간 | 토끼 아가씨     <- skill 3587, the lines of
#                                               character 54 (@0: the shared ones)
#     w: 【토끼 아가씨】 / 첫 줄 / 둘째 줄    <- one line each; " / " = new line
#     w: …                                   <- several: one picked at random
# A skill with "w:" lines gets only those (its old lines go); faces stay
# the old ones'. Lines starting with # are left out.
#==============================================================================
module MoeBattleWords
  def self.files
    Dir.glob(MoeHome::ROOT + "Words/cecil_battle_words*.txt").sort
  end

  def self.read
    out = {}
    files.each do |f|
      text = File.open(f, "rb") { |io| io.read }.force_encoding("UTF-8")
      text = text[1..-1] if text[0] == "\uFEFF"
      cur = nil
      text.each_line do |raw|
        line = raw.chomp
        if line =~ /\A\[(\d+)@(\d+)\]/
          cur = [$1.to_i, $2.to_i]
        elsif cur && line =~ /\A\s+w:\s?(.*)\z/
          t = $1.strip
          (out[cur] ||= []) << t.gsub(" / ", "\n") unless t.empty?
        end
      end
    end
    out
  end

  def self.key_in(h, sid)
    h && h.keys.select { |k| k.respond_to?(:include?) ? k.include?(sid) : k == sid }.last   # (the game takes the last)
  end

  def self.apply
    return unless defined?(NWConst::Actor::SKILL_WORDS)
    words = NWConst::Actor::SKILL_WORDS
    n = 0
    read.each do |(sid, wid), lines|
      targets = [wid]
      if wid == 0   # the shared lines were copied to every character
        k0 = key_in(words[0], sid)
        old = k0 && words[0][k0]
        words.each { |aid, h| targets << aid if aid != 0 && h.is_a?(Hash) && (k = key_in(h, sid)) && h[k] == old }
      end
      targets.uniq.each do |aid|
        h = words[aid]
        next unless h.is_a?(Hash)
        k = key_in(h, sid) || [sid]
        e = (h[k] || {}).dup
        faces = e.select { |kk, v| kk.to_s =~ /\Aword_/ && v.is_a?(Array) }.sort_by { |kk, _| kk.to_s[/\d+/].to_i }.map { |_, v| v[1, 2] }
        e.delete_if { |kk, _| kk.to_s =~ /\Aword_/ }
        lines.each_with_index do |t, i|
          f = faces[i] || faces.last || ["", 0]
          e["word_#{i + 1}".to_sym] = [t, f[0], f[1]]
        end
        h[k] = e
        n += 1
      end
    end
    p "MoeBattleWords: #{n} replaced" if $TEST
  rescue => err
    p "MoeBattleWords: #{err.message}" if $TEST
  end
end
MoeBattleWords.apply

#==============================================================================
# Cecil race (tribe) unlocks
#   Mt. Amos, Micaela's death (map 645 ev 25)  : Imp
#   End of the first part, Tartarus escape (634) : Youma, Ajin
#   End of the middle part, last battle (750/751): Lower Angel, at level 10
#   Luka's original Lower Angel awakenings (Spirit Forest 128 / Pocket Castle
#   dream 628) are skipped, since Cecil gets it at the end of the middle part.
#   After each unlock: Alice's or Ilias's talk about it (Scenes/race_*.txt)
#==============================================================================
module MoeTribe
  IMP = 175; YOUMA = 158; AJIN = 167; ANGEL = 362

  def self.c(code, indent, params)
    RPG::EventCommand.new(code, indent, params)
  end

  # Alice's / Ilias's talk right after an unlock (her route: switch 5 = Ilias)
  #   Patch/Cecil/Scenes/race_<imp|ajin|angel>_<alice|ilias>.txt; no file: none
  SCENE = { IMP => "imp", AJIN => "ajin", ANGEL => "angel" }
  # the level a tribe starts at when unlocked (others: 1). Lower Angel comes
  # at 10, the level Middle Angel asks for
  LEVEL = { ANGEL => 10 }

  def self.talk(ids)
    kind = ids.map { |i| SCENE[i] }.compact.first
    return [] unless kind
    who = ($game_switches && $game_switches[5]) ? "ilias" : "alice"
    scene = MoeScene.load(MoeHome::ROOT + "Scenes/race_#{kind}_#{who}.txt", nil)
    (scene || []).map { |cmd| RPG::EventCommand.new(cmd.code, cmd.indent + 1, cmd.parameters) }
  rescue
    []
  end

  # commands that unlock the given tribes with a short message
  def self.unlock_cmds(ids, lines, result)
    cond = ids.map { |i| "!actor_class_level_over?(1, #{i}, 1)" }.join(" || ")
    l = [c(111, 0, [12, cond]), c(101, 1, ["", 0, 0, 2])]
    lines.each { |t| l << c(401, 1, [t]) }
    l << c(250, 1, [RPG::SE.new("Saint7", 80, 100)])
    ids.each { |i| l << c(355, 1, ["set_class_level(1, #{i}, #{LEVEL[i] || 1}, false, false)"]) }
    l << c(101, 1, ["", 0, 0, 2])
    l << c(401, 1, [result])
    l.concat(talk(ids))
    l << c(0, 1, [])
    l << c(412, 0, [])
    l
  end

  # [map_id, event_id, anchor test, commands]
  POINTS = [
    [645, 25, lambda { |cmd| cmd.code == 401 && cmd.parameters[0] == "루카는 용사로 전직했다!" },
     [[IMP], ["미카엘라의 빛이 스며드는 순간――",
              "세실 안에 잠들어 있던 작은 마성이, 눈을 떴다……"],
      "세실은 「임프」 종족을 해금했다!"]],
    [634, 1, lambda { |cmd| cmd.code == 122 && cmd.parameters[0] == 1001 && cmd.parameters[4] == 19 },
     [[YOUMA, AJIN], ["타르타로스를 빠져나온 세실의 몸에,",
                      "싸워 온 마물들의 힘이 스며들어 간다……"],
      "세실은 「요마」「아인」 종족을 해금했다!"]],
    [750, 12, lambda { |cmd| cmd.code == 122 && cmd.parameters[0] == 1001 && cmd.parameters[4] == 34 },
     [[ANGEL], ["빛과 어둠의 싸움을 넘어,",
                "세실의 등에 희미한 빛의 날개가 떠오른다……"],
      "세실은 「하위 천사」 종족을 해금했다!"]],
    [751, 13, lambda { |cmd| cmd.code == 122 && cmd.parameters[0] == 1001 && cmd.parameters[4] == 34 },
     [[ANGEL], ["빛과 어둠의 싸움을 넘어,",
                "세실의 등에 희미한 빛의 날개가 떠오른다……"],
      "세실은 「하위 천사」 종족을 해금했다!"]],
  ]
  SKIP_ANGEL = [[128, 59], [628, 2]]
  ANGEL_TEST = "actor_class_level_over?(1, 362, 1)"

  def self.patch(map_id, event_id, list)
    POINTS.each do |m, e, test, args|
      next unless m == map_id && e == event_id
      i = list.index { |cmd| test.call(cmd) }
      next unless i && list[i].indent == 0
      list = list[0..i] + unlock_cmds(*args) + list[(i + 1)..-1]
    end
    if SKIP_ANGEL.include?([map_id, event_id])
      list = list.map do |cmd|
        if cmd.code == 111 && cmd.parameters == [12, ANGEL_TEST]
          RPG::EventCommand.new(111, cmd.indent, [12, "true"])   # never run the Lower Angel awakening
        else
          cmd
        end
      end
    end
    list
  end
end

class Game_Interpreter
  alias moe_tribe_setup setup
  def setup(list, event_id = 0)
    __moe_a = [list, event_id]
    begin
      list = MoeTribe.patch($game_map.map_id, event_id, list) if list && event_id > 0
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "tribe.rb setup")
      list, event_id = __moe_a
    end
    moe_tribe_setup(list, event_id)
  end
end

#==============================================================================
# Cecil: low-HP boost also applies to pleasure-attribute skills
#   (dress and Hakuto mode: nightmare-attribute skills instead)
#   Same strength as each form's Hero-skill low-HP boost
#   (normal 200, dress 100, Hakuto 200, 1752 form 200).
#   Pleasure skills = damage element 2 (쾌락) or <攻撃属性 ... 2 ...>.
#==============================================================================
module MoePinch
  RATE = { 1 => 200, 2 => 100, 3 => 200, 4 => 200 }
  ELEMENT = { 1 => 2, 2 => 52, 3 => 52, 4 => 2 }   # 2 = 쾌락, 52 = 나이트메어 (dress / Hakuto mode)
  def self.element_skill?(s, el)
    return false unless s && s.name && !s.name.empty?
    (s.damage && s.damage.element_id == el) || s.note.to_s =~ /<攻撃属性[^>]*\b#{el}\b/
  end

  def self.apply
    return unless $data_actors && $data_skills
    add_boost unless @applied_to.equal?($data_actors)   # once per database
    @applied_to = $data_actors
    fix_text
  end

  def self.add_boost
    by_el = {}
    ELEMENT.values.uniq.each do |el|
      by_el[el] = []
      $data_skills.each { |s| by_el[el] << s.id if element_skill?(s, el) }
    end
    RATE.each do |aid, rate|
      ids = by_el[ELEMENT[aid]]
      a = $data_actors[aid]
      next unless a
      hash = {}
      ids.each { |i| hash[i] = rate / 100.0 }
      a.send(:add_feature, NWFeature::FEATURE_MULTI_BOOSTER, NWFeature::Booster::PINCHI_SKILL, hash)
      a.change_features if a.respond_to?(:change_features)
      a.setting_feature_data if a.respond_to?(:setting_feature_data)
    end
  rescue => e
    p "MoePinch boost: #{e.class} #{e.message}" if $TEST
  end

  # Ability text; done again whenever applied, as other mods may reset it.
  # The low-HP line is found by its start, whatever the translation's wording
  # ("「용사 기술」이 폭발적으로 강화", "「용사 기술」가 폭발적으로 강화", ...):
  # the element's skills are named after the boosted skill kinds.
  PINCH_LINE = /\A(남은 HP가 적을수록 )((?:「[^」]*」)+)\s*(?:이|가|의)?\s*(.*)\z/
  ELEMENT_WORD = { 1 => "「쾌락」", 2 => "「나이트메어」", 3 => "「나이트메어」", 4 => "「쾌락」" }

  def self.with_particle(word)
    ch = word.sub(/」\z/, "")[-1]
    code = ch ? ch.ord - 0xAC00 : -1
    code >= 0 && code < 11172 && code % 28 != 0 ? "과" : "와"
  end

  def self.pinch_line(aid, line)
    return line unless line.is_a?(String)
    t = line.dup.force_encoding("UTF-8")
    return line unless t.valid_encoding?
    word = ELEMENT_WORD[aid]
    return line if word.nil? || t.include?(word)
    m = PINCH_LINE.match(t)
    return line unless m && m[2].include?("용사 기술")
    "#{m[1]}#{m[2]}#{with_particle(m[2])} #{word} 속성 기술이 #{m[3]}"
  end

  # Cecil draws monsters to her: 4 times the chance that a beaten monster asks
  # to join (every form of hers). Only her usual form's ability list says so,
  # in plain words.
  RECRUIT_RATE = 4.0
  RECRUIT_LINE = "마물이 동료로 이끌릴 확률이 높아진다"
  RECRUIT_SHOWN = [1]

  def self.fix_text
    lib = NWConst::Library::ACTOR_FIX_ABILITY rescue nil
    if lib
      RATE.each_key do |aid|
        next unless lib[aid].is_a?(Array)
        lib[aid] = lib[aid].map { |t| pinch_line(aid, t) }
      end
      RECRUIT_SHOWN.each do |aid|
        next unless lib[aid].is_a?(Array)
        lib[aid] = lib[aid] + [RECRUIT_LINE] unless lib[aid].any? { |t| t.to_s.dup.force_encoding("UTF-8") == RECRUIT_LINE }
      end
    end
  rescue => e
    p "MoePinch: #{e.class} #{e.message}" if $TEST
  end
end

module DataManager
  class << self
    alias moe_pinch_load_normal_database load_normal_database
    def load_normal_database
      moe_pinch_load_normal_database
      begin
        MoePinch.apply
      rescue StandardError => __moe_e
        MoeGuard.log(__moe_e, "pinch.rb load_normal_database")
        nil
      end
    end

    # When the mod is loaded after the database (Mod Framework loads mods only
    # when a game starts), the boost and its text are put in at that point.
    if method_defined?(:setup_new_game)
      alias moe_pinch_setup_new_game setup_new_game
      def setup_new_game(*a)
        __moe_a = [a]
        begin
          MoePinch.apply
        rescue StandardError => __moe_e
          MoeGuard.log(__moe_e, "pinch.rb setup_new_game")
          a = __moe_a[0]
        end
        moe_pinch_setup_new_game(*a)
      end
    end

    if method_defined?(:extract_save_contents)
      alias moe_pinch_extract_save_contents extract_save_contents
      def extract_save_contents(*a)
        r = moe_pinch_extract_save_contents(*a)
        begin
          MoePinch.apply
        rescue StandardError => __moe_e
          MoeGuard.log(__moe_e, "pinch.rb extract_save_contents")
        end
        r
      end
    end
  end
end

MoePinch.apply   # database already loaded (late load)

# The ability text is put in again right before a screen draws it, in case
# another mod put the game's own text back after the game started.
module MoePinch
  def self.hook_draw(klass, name)
    return unless klass && klass.method_defined?(name)
    klass.class_eval do
      alias_method :"moe_pinch_#{name}", name
      define_method(name) do |*a|
        MoePinch.fix_text
        send(:"moe_pinch_#{name}", *a)
      end
    end
  rescue
    nil
  end
end
MoePinch.hook_draw((Foo::Status::Window_MainStatus rescue nil), :fix_ability_refresh)
MoePinch.hook_draw((Window_Library_RightMain rescue nil), :draw_actor_fix_ability)

class Game_Actor
  if method_defined?(:collect_rate)
    alias moe_recruit_collect_rate collect_rate
    def collect_rate
      r = moe_recruit_collect_rate
      luca? ? r * MoePinch::RECRUIT_RATE : r
    rescue
      r
    end
  end
end

#==============================================================================
# Cecil hit messages: replaces enemy skill battle messages that name Luka
#   Source: Patch/Words/cecil_hit_messages.txt  ([id] / m1: / m2:)
# Hides enemy "ero_" animations (sexual-attack CG) when the target is Cecil.
#==============================================================================
module MoeHitMsg
  FILE = MoeHome::ROOT + "Words/cecil_hit_messages.txt"

  # [[skill id, 1 or 2, text], ...] read once from the file
  # skills of monsters that look like children: their battle text is shown
  # as censored (whatever the files say), like their scenes
  KEEP = [3559, 3560, 3645, 3646, 3721, 3954, 3955, 3974, 4184, 5087,
          3546, 3547, 3548, 3554, 3555, 3556, 3716, 3717, 3742, 3986, 4997,
          5238, 5239, 5240, 5241]
  CENSORED_M1 = " [검열된 대사입니다]"   # after the attacker's name

  def self.entries
    return @entries if @entries
    @entries = []
    # cecil_hit_messages.txt and any cecil_hit_messages_*.txt (more skills)
    files = Dir.glob(MoeHome::ROOT + "Words/cecil_hit_messages*.txt").sort
    files.each do |f|
      text = File.open(f, "rb") { |io| io.read }
      text.force_encoding("UTF-8")
      next unless text.valid_encoding?
      text = text[1..-1] if text[0] == "\uFEFF"
      cur = nil
      text.each_line do |raw|
        line = raw.chomp.sub(/\r\z/, "")
        next if line.start_with?("#")
        if line =~ /\A\[(\d+)\]/
          cur = $1.to_i
        elsif cur && line =~ /\A\s*m([12]):\s?(.*)\z/
          @entries << [cur, $1.to_i, $2]
        end
      end
    end
    @entries
  end

  # Puts the messages in. Done again at game start, at load and at each
  # battle, because other mods loaded later may put their own texts back.
  def self.apply
    return unless $data_skills
    entries.each do |id, n, msg|
      sk = $data_skills[id]
      next unless sk
      if n == 1
        sk.message1 = msg unless sk.message1 == msg
      else
        sk.message2 = msg unless sk.message2 == msg
      end
    end
  rescue => e
    p "MoeHitMsg: #{e.class} #{e.message}" if $TEST
  end
end

module DataManager
  class << self
    alias moe_hitmsg_load_normal_database load_normal_database
    def load_normal_database
      moe_hitmsg_load_normal_database
      begin
        MoeHitMsg.apply
      rescue StandardError => __moe_e
        MoeGuard.log(__moe_e, "hitmsg.rb load_normal_database")
        nil
      end
    end

    if method_defined?(:setup_new_game)
      alias moe_hitmsg_setup_new_game setup_new_game
      def setup_new_game(*a)
        r = moe_hitmsg_setup_new_game(*a)
        begin
          MoeHitMsg.apply
        rescue StandardError => __moe_e
          MoeGuard.log(__moe_e, "hitmsg.rb setup_new_game")
        end
        r
      end
    end

    if method_defined?(:extract_save_contents)
      alias moe_hitmsg_extract_save_contents extract_save_contents
      def extract_save_contents(*a)
        r = moe_hitmsg_extract_save_contents(*a)
        begin
          MoeHitMsg.apply
        rescue StandardError => __moe_e
          MoeGuard.log(__moe_e, "hitmsg.rb extract_save_contents")
        end
        r
      end
    end
  end
end

MoeHitMsg.apply   # database already loaded (late load)

class Scene_Battle
  if method_defined?(:start)
    alias moe_hitmsg_start start
    def start
      begin
        MoeHitMsg.apply
        MoePinch.apply if defined?(MoePinch)
      rescue StandardError => __moe_e
        MoeGuard.log(__moe_e, "hitmsg.rb start")
      end
      moe_hitmsg_start
    end
  end

  alias moe_hide_ero_show_normal_animation show_normal_animation
  def show_normal_animation(targets, animation_id, mirror = false)
    anim = $data_animations[animation_id]
    if anim && anim.name.to_s =~ /\Aero_/i
      t2 = (targets.reject { |t| t.actor? && t.respond_to?(:luca?) && t.luca? } rescue targets)
      return if t2.empty?
      targets = t2
    end
    moe_hide_ero_show_normal_animation(targets, animation_id, mirror)
  end
end

#==============================================================================
# Replacement H-attack CG by the attacker's race (when the target is Cecil)
#   Instead of the hidden "ero_" CG, shows Patch/Pictures/<race> h attack a/b.png
#   (a or b at random among the files that exist). No file -> nothing shown.
#==============================================================================
module MoeHRace
  NAMES = {
    :인간 => "human", :음마 => "imp", :요마 => "youma", :아인 => "ajin", :천사 => "angel",
    :아포토시스 => "apoptosis", :벌레 => "insect", :식물 => "plant", :돌 => "stone",
    :마수 => "beast", :슬라임 => "slime", :키메라 => "chimera", :용 => "dragon",
    :고스트 => "ghost", :인어 => "mermaid", :해서종 => "sea", :라미아 => "lamia",
    :스킬라 => "scylla", :요호 => "kitsune", :엘프 => "elf", :새 => "bird", :요정 => "fairy",
    :좀비 => "zombie", :육서종 => "land", :흡혈귀 => "vampire", :로이드 => "roid",
  }   # 요정 (fairy) is intentionally not mapped
  # The same races as the Japanese data names them (some setups keep these).
  JA = {
    "人間" => "human", "淫魔" => "imp", "妖魔" => "youma", "亜人" => "ajin", "天使" => "angel",
    "アポトーシス" => "apoptosis", "虫" => "insect", "昆虫" => "insect", "植物" => "plant",
    "石" => "stone", "岩石" => "stone", "ストーン" => "stone", "魔獣" => "beast",
    "スライム" => "slime", "キメラ" => "chimera", "竜" => "dragon", "龍" => "dragon",
    "ドラゴン" => "dragon", "ゴースト" => "ghost", "人魚" => "mermaid", "海棲種" => "sea",
    "ラミア" => "lamia", "スキュラ" => "scylla", "妖狐" => "kitsune", "エルフ" => "elf","妖精" => "fairy",
    "鳥" => "bird", "ゾンビ" => "zombie", "陸棲種" => "land", "吸血鬼" => "vampire",
    "ヴァンパイア" => "vampire", "ロイド" => "roid",
  }
  PIC_NO   = 99
  FADE_IN  = 30
  SHOW     = 120   # frames it stays (60 = 1 s); battle speed-up does not shorten it
  SKIP_AFTER = 30  # after this many frames, Enter / Esc ends it early
  FADE_OUT = 30

  def self.race_of(battler)
    e = battler.enemy
    e = e.base_enemy if e.respond_to?(:base_enemy) && e.base_enemy
    e.data_ex.fetch(:lib_category, nil)
  rescue
    nil
  end

  # Writes why a race CG did or didn't show to cecil_log.txt (next to Game.exe),
  # at most 300 lines a session, so a missing CG can be traced.
  def self.log(msg)
    @logged = @logged.to_i + 1
    return if @logged > 300
    File.open("cecil_log.txt", "ab") do |f|
      t = "[#{Time.now.strftime('%H:%M:%S')}] race CG: #{msg}\n"
      t.force_encoding("ASCII-8BIT") rescue nil
      f.write(t)
    end
  rescue Exception
  end

  def self.picture_for(battler)
    race = race_of(battler)
    base = NAMES[race] || JA[race.to_s]
    return nil unless base
    found = ["a", "b"].map { |v| "#{base} h attack #{v}" }.select do |n|
      MoePictureOverride.resolve("Graphics/Pictures/" + n) !~ /\AGraphics\//i
    end
    found.empty? ? nil : found[rand(found.size)]
  end
end

class Scene_Battle
  alias moe_hrace_show_normal_animation show_normal_animation
  def show_normal_animation(targets, animation_id, mirror = false)
    anim = $data_animations[animation_id]
    if anim && anim.name.to_s =~ /\Aero_/i
      cecil = targets.any? { |t| t.actor? && t.respond_to?(:luca?) && t.luca? }
      by_enemy = @subject && @subject.enemy?
      if cecil && by_enemy
        act = @subject.current_action
        if act && act.equal?(@moe_hrace_act)
          MoeHRace.log("#{anim.name}: same action, already shown")
        else
          @moe_hrace_act = act
          pic = MoeHRace.picture_for(@subject)
          MoeHRace.log("#{anim.name} by #{@subject.name rescue '?'} (race #{MoeHRace.race_of(@subject)}): " +
                       (pic ? "showing #{pic}" : "no picture file for this race"))
          moe_show_hrace(pic)
        end
      else
        MoeHRace.log("#{anim.name}: skipped (targets Cecil: #{cecil}, by an enemy: #{by_enemy ? true : false})")
      end
    end
    moe_hrace_show_normal_animation(targets, animation_id, mirror)
  end

  def moe_show_hrace(name, show = MoeHRace::SHOW)
    return unless name
    pic = $game_troop.screen.pictures[MoeHRace::PIC_NO]
    pic.show(name, 1, Graphics.width / 2, Graphics.height / 2, 100, 100, 0, 0)
    pic.move(1, Graphics.width / 2, Graphics.height / 2, 100, 100, 255, 0, MoeHRace::FADE_IN)
    moe_hrace_wait(MoeHRace::FADE_IN)
    moe_hrace_wait(show, true)
    pic.move(1, Graphics.width / 2, Graphics.height / 2, 100, 100, 0, 0, MoeHRace::FADE_OUT)
    moe_hrace_wait(MoeHRace::FADE_OUT)
    pic.erase
  end

  # waits whole frames (not shortened by the battle's speed); a long hold can
  # be ended early with Enter or Esc
  def moe_hrace_wait(frames, skippable = false)
    frames.times do |i|
      respond_to?(:update_for_wait) ? update_for_wait : abs_wait(1)
      break if skippable && i >= MoeHRace::SKIP_AFTER && (Input.trigger?(:C) || Input.trigger?(:B))
    end
  end
end
#==============================================================================
# Cecil is a woman to enemy skills
#   Enemy skills pick their target by sex (<使用対象 ...>). Luka counts as
#   "Luka" only, so the male version of a paired attack always hit him.
#   Cecil counts as Luka and female, and where a male-only attack has a
#   female version, the male one no longer targets her: the enemy uses the
#   female version on her instead. A female version is one of the same name,
#   or, for an enemy's own male-only attack, any attack for women that every
#   enemy using it also has (most pairs are named differently, such as
#   소악마 핸드잡 / 소악마의 손가락 기술). Male-only attacks with no female
#   version anywhere still target her as before, and so do attacks no enemy
#   chooses itself (ones a battle event makes an enemy use on Luka).
#==============================================================================
module MoeSex
  def self.raw_scope(item)
    item.data_ex.fetch(:ext_scope, NWSex::ALL)
  rescue
    NWSex::ALL
  end

  # Names of skills that have a version for women (not open to everyone)
  def self.female_names
    return @names if @names && @for.equal?($data_skills)
    @for = $data_skills
    @names = {}
    ($data_skills || []).each do |s|
      next unless s && s.name && !s.name.empty?
      v = raw_scope(s)
      @names[s.name] = true if female?(v)
    end
    @names
  end

  def self.female?(v)
    v != NWSex::ALL && (v & NWSex::FEMALE) != 0
  end

  def self.male_only?(v)
    v != NWSex::ALL && (v & NWSex::LUCA) != 0 && (v & NWSex::FEMALE) == 0
  end

  # ids of male-only enemy attacks whose every user also has an attack for women
  def self.paired_ids
    return @paired if @paired && @pfor == [$data_skills.object_id, $data_enemies.object_id]
    @pfor = [$data_skills.object_id, $data_enemies.object_id]
    @paired = {}
    return @paired unless $data_skills && $data_enemies
    users = {}
    $data_enemies.each do |e|
      next unless e && e.actions
      ids = e.actions.map { |a| a.skill_id }
      has_f = ids.any? { |i| s = $data_skills[i]; s && female?(raw_scope(s)) }
      ids.uniq.each { |i| (users[i] ||= []) << has_f }
    end
    @used = {}
    users.each do |i, flags|
      s = $data_skills[i]
      next unless s
      @used[s.id] = true
      @paired[s.id] = true if male_only?(raw_scope(s)) && flags.all?
    end
    @paired
  rescue
    @paired ||= {}
  end

  def self.male_twin?(item)
    return false unless item.is_a?(RPG::Skill)
    v = raw_scope(item)
    return false unless male_only?(v)
    # only attacks enemies choose themselves; ones an event makes them use on
    # Luka (forced actions and the like) keep targeting her
    paired = paired_ids
    return false unless @used && @used[item.id]
    female_names[item.name] || paired[item.id] ? true : false
  rescue
    false
  end
end

class RPG::UsableItem
  if method_defined?(:ext_scope)
    alias moe_sex_ext_scope ext_scope
    def ext_scope
      v = moe_sex_ext_scope
      (v != NWSex::ALL && MoeSex.male_twin?(self) ? (v & ~NWSex::LUCA) : v) rescue v
    end
  end
end

class Game_Actor
  if method_defined?(:sex)
    alias moe_sex_sex sex
    def sex
      s = moe_sex_sex
      luca? ? (s | NWSex::FEMALE) : s
    rescue
      s
    end
  end
end

#==============================================================================
# Insertion pictures: an enemy skill that puts a penis into Cecil (vaginal)
# or into her anus (anal) shows "cecil vaginal" / "cecil anal" when it hits
# her; if she falls (dies) by it, or while still bound by such a skill,
# "cecil vaginal f" / "cecil anal f" ("cecil anal f" missing -> "cecil anal"),
# and when she falls bound in it the battle log says "세실은 보지가 / 항문이
# 가득 채워져 쓰러졌다……". After an H picture a binding skill brought she
# says one of BIND_LINES (아읏! / 우와아!? / …); when she falls bound in it, one
# of FALL_LINES before the fall line.
# These come before the race CGs (<race> h attack a/b): a listed skill shows
# its own picture, not the race one, and while she is still bound in it no
# race CG shows at all. Files in Patch/Cecil/Pictures.
# The skills: the two lists made from the game's skill texts
# (Bind_skills_vagina_penis.txt, Anal_insertion_skills.txt); the skills only
# monsters that look like children use are not in them.
#==============================================================================
module MoeInsert
  VAGINAL = [3587, 3588, 3638, 3639, 3640, 3652, 3653, 3667, 3668, 3693, 3694,
             3809, 3810, 3811, 3887, 3929, 3967, 4006, 4059, 4073, 4074, 4083,
             4118, 4203, 4321, 4660, 4662, 4719, 4747, 4936, 4956, 4957,
             5078, 5263, 5264, 5286, 5310, 5331, 5475, 5476, 5508, 5520, 5585, 5586]
  ANAL = [3783, 4093, 4095, 4163, 4178, 4887, 4911, 4933, 4947, 5062, 5121, 5417]
  # More forced binds turned into insertions (the monster's bind-and-rape
  # skills that rode the man, now taking Cecil with a member made by magic).
  # Skills any child-looking monster uses are not in these.
  VAGINAL_MORE = [3623, 3651, 3874, 3886, 3917, 3965, 4025, 4053, 4058, 4117, 4201,
                  4237, 4446, 4639, 4746, 4766, 4866, 4935, 4977, 4989, 5005, 5030,
                  5067, 5116, 5145, 5203, 5261, 5285, 5295, 5309, 5330, 5347, 5362,
                  5376, 5423, 5519, 5546, 3498, 3521, 3549, 3557, 3596, 3644, 3758, 3974, 3976, 4252, 4696, 5087, 5256, 5457,]
  ANAL_MORE = [4787, 5105, 5583,
               # tentacle / tail / ovipositor attacks taken as going in from behind
               3541, 3618, 3671, 3675, 3711, 3821, 3823, 3860, 4046, 4127, 4149, 4153,
               4162, 4169, 4177, 4301, 4309, 4327, 4479, 4483, 4745, 4788, 4942, 4945,
               4950, 5021, 5054, 5055, 5057, 5065, 5066, 5124, 5391, 5416, 5418, 5436, 
3951, 4081, 4463, 5211, 5245, 5319, 5449, 5465, 5507, 5553, 5563]
  # Third round: the attacks that go on while she is held in those binds
  # (riding, pistons, the inner walls ...), the monsters' other intercourse
  # attacks, and early monsters' attacks on the crotch, so it happens from
  # the first battles to the last
  VAGINAL_MORE.concat [3624, 3875, 3918, 3930, 3966, 4007, 4026, 4054, 4119, 4202,
                   4238, 4447, 4640, 4661, 4674, 4720, 4767, 4867, 4978, 4990,
                   5006, 5031, 5068, 5079, 5080, 5081, 5090, 5095, 5117, 5146,
                   5204, 5244, 5262, 5296, 5332, 5348, 5363, 5377, 5424, 5547,
                   2473, 2765, 4946, 5056,
                   3505, 3682, 3729, 3795, 4459, 4816]
  ANAL_MORE.concat [5584]   # Snake End, while held (its start is anal)
  # Fourth round, for the final chapters: the tentacle queen's attacks
  # (Queen Scylla, Asmodeus ...), the arachnes' silk pot, the lewd flower
  VAGINAL_MORE.concat [5589, 5590, 5338, 4642]
  ANAL_MORE.concat [5587, 5588]
  # Fifth round: forced binds from behind, for monsters whose attacks while
  # holding her already go in from behind (tentacles, tails, ovipositor), so
  # the bind itself starts it, from the early game to the last
  ANAL_MORE.concat [3538, 3617, 3820, 3822, 3827, 3859, 3861, 4038, 4045, 4091,
                    4102, 4126, 4148, 4152, 4161, 4167, 4168, 4300, 4308, 4460,
                    4461, 4478, 4482, 4669, 4786, 5123, 5368, 5414]
  # Your own: Patch/Cecil/Words/cecil_insert_skills.txt
  #   질: 3000, 3001          항문: 4000
  #   질·촉수: 1234           항문·꼬리: 5678     (what goes in, for the tag)
  USER_FILE = MoeHome::ROOT + "Words/cecil_insert_skills.txt"
  USER_WHAT = {}

  def self.user_lists
    v = []; a = []
    return [v, a] unless File.file?(USER_FILE)
    text = File.open(USER_FILE, "rb") { |f| f.read }.force_encoding("UTF-8")
    text = text[1..-1] if text[0] == "\uFEFF"
    text.each_line do |raw|
      line = raw.strip
      next if line.empty? || line.start_with?("#")
      next unless line =~ /\A(질|항문)(?:\s*[·.]\s*(\S+?))?\s*[:：]\s*(.*)\z/
      place, w, nums = $1, $2, $3
      ids = nums.scan(/\d+/).map(&:to_i)
      (place == "질" ? v : a).concat(ids)
      ids.each { |i| USER_WHAT[i] = w } if w && !w.empty?
    end
    [v, a]
  rescue
    [[], []]
  end

  uv, ua = user_lists
  VAGINAL_MORE.concat(uv - VAGINAL - VAGINAL_MORE - ANAL - ANAL_MORE)
  ANAL_MORE.concat(ua - VAGINAL - VAGINAL_MORE - ANAL - ANAL_MORE - uv)
  VAGINAL.concat(VAGINAL_MORE)
  ANAL.concat(ANAL_MORE)
  PICS = { :vaginal => ["cecil vaginal", "cecil vaginal f"], :anal => ["cecil anal", "cecil anal f"] }
  # at each turn start while she stays held in it (bound, could not break free)
  TURN_PICS = { :vaginal => "cecil vaginal-m", :anal => "cecil anal-m" }

  # the turn-start picture: its own (-m) file, else the hit picture
  def self.turn_pic(kind)
    n = TURN_PICS[kind]
    return n if n && found(n)
    pic(kind, false)
  end
  BOUND = [4, 6]   # bound / bound for good (the game's states)
  # the line when she falls bound in it (after the picture)
  FALL_TEXT = { :vaginal => "%s은 보지가 가득 채워져 쓰러졌다……",
                :anal    => "%s은 항문이 가득 채워져 쓰러졌다……" }
  FALL_WAIT = 90   # frames the line stays
  # what she says (one at random) after an H picture a binding skill brought
  BIND_LINES = ["아읏!", "우와아!?", "꺄악!?", "아흐읏!?", "아...?!!어라...?", "히익!?"]
  # what she says (one at random) when she falls bound in it, before the fall line
  FALL_LINES = ["꺄아아아아!!", "아흐으으읏!?", "우우... 부활을...", "뒤는 부탁할게...", "이럴수가...", "아히이이이이!!"]

  # a binding skill (bind start / during bind / during the bind for good)
  def self.binding?(item)
    item.is_a?(RPG::Skill) && ([65, 66].include?(item.stype_id) || item.note.to_s =~ /拘束開始技/)
  rescue
    false
  end

  # skill id -> :vaginal / :anal, built once from the lists (a lookup in
  # place of searching both lists on every enemy action)
  def self.kind_table
    t = {}
    ANAL.each { |i| t[i] = :anal }
    VAGINAL.each { |i| t[i] = :vaginal }
    t
  end

  def self.kind(item)
    return nil unless item.is_a?(RPG::Skill)
    (@kind_of ||= kind_table)[item.id]
  end

  def self.found(n)
    MoePictureOverride.resolve("Graphics/Pictures/" + n) !~ /\AGraphics\//i
  rescue
    false
  end

  # the picture for a kind: on the hit, or at her fall
  def self.pic(kind, fall)
    a, f = PICS[kind]
    return a if !fall && found(a)
    return f if fall && found(f)
    return a if fall && found(a)
    nil
  end

  def self.cecil(list)
    (list || []).find { |t| t.actor? && t.respond_to?(:luca?) && t.luca? }
  end

  def self.bound?(b)
    BOUND.any? { |s| b.state?(s) }
  rescue
    false
  end

  def self.log(t)
    MoeHRace.log(t) if defined?(MoeHRace) && MoeHRace.respond_to?(:log)
  end
end

# a listed skill with its picture there: no race CG for it
if defined?(MoeHRace)
  class << MoeHRace
    alias moe_insert_picture_for picture_for
    def picture_for(battler)
      act = battler.respond_to?(:current_action) && battler.current_action
      k = act && act.respond_to?(:item) && MoeInsert.kind(act.item)
      if k && MoeInsert.pic(k, false)
        MoeInsert.log("#{act.item.name rescue '?'}: insertion skill (#{k}), its picture comes first")
        return nil
      end
      # Cecil still in it (bound by such a skill): no race CG on top of it
      c = MoeInsert.cecil($game_party.members) rescue nil
      if c && (k0 = c.instance_variable_get(:@moe_insert)) && MoeInsert.bound?(c)
        MoeInsert.log("Cecil is in it (#{k0}): no race CG")
        return nil
      end
      moe_insert_picture_for(battler)
    end
  end
end

class Scene_Battle
  if method_defined?(:show_animation)
    alias moe_insert_show_animation show_animation
    def show_animation(targets, animation_id)
      __moe_a = [targets, animation_id]
      begin
        @moe_insert_targets = targets if @subject && @subject.enemy?
      rescue StandardError => __moe_e
        MoeGuard.log(__moe_e, "insert.rb show_animation")
        targets, animation_id = __moe_a
      end
      moe_insert_show_animation(targets, animation_id)
    end
  end

  alias moe_insert_use_item use_item
  def use_item(*a)
    @moe_insert_targets = nil
    r = moe_insert_use_item(*a)
    moe_insert_after
    r
  end

  # after an H picture (race CG or insertion) that an enemy's binding skill
  # brought: one of Cecil's lines (no face), as the game's battle lines
  alias moe_bindline_show_hrace moe_show_hrace
  def moe_show_hrace(name, *a)
    r = moe_bindline_show_hrace(name, *a)
    begin
      moe_bind_line if name
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "insert.rb moe_show_hrace")
    end
    r
  end

  def moe_bind_line
    s = @subject
    return unless s && s.respond_to?(:enemy?) && s.enemy?
    act = s.current_action
    return unless act && act.respond_to?(:item) && MoeInsert.binding?(act.item)
    c = MoeInsert.cecil($game_party.members) || MoeInsert.cecil(@moe_insert_targets)
    return if c.nil? || c.dead?
    return if $game_system && $game_system.conf[:bt_skip]
    moe_insert_say(c, MoeInsert::BIND_LINES.sample)
  rescue
    nil
  end

  # one of Cecil's lines in the battle line window (no face)
  def moe_insert_say(c, t)
    return if $game_system && $game_system.conf[:bt_skip]
    MoeInsert.log("Cecil says: #{t}")
    return unless defined?(Word)
    Word.new("【#{c.name}】\\n#{t}", "", 0).execute
    wait_for_message if respond_to?(:wait_for_message)
  rescue
    nil
  end

  # "세실은 보지가 / 항문이 가득 채워져 쓰러졌다……" in the battle log
  def moe_insert_fall_text(c, k)
    moe_insert_say(c, MoeInsert::FALL_LINES.sample)
    t = format(MoeInsert::FALL_TEXT[k], c.name)
    MoeInsert.log("fall line: #{t}")
    return unless @log_window && @log_window.respond_to?(:add_text)
    @log_window.add_text(t)
    moe_hrace_wait(MoeInsert::FALL_WAIT, true)
    @log_window.clear if @log_window.respond_to?(:clear)
  rescue
    nil
  end

  def moe_insert_after
    s = @subject
    return unless s && s.enemy?
    act = s.current_action
    item = act && act.item
    c = MoeInsert.cecil(@moe_insert_targets)
    return unless c
    k = MoeInsert.kind(item)
    # never for a monster that looks like a child (the same rule as the
    # defeat; also covers skills added in cecil_insert_skills.txt)
    k = nil if k && defined?(MoeLines) && MoeLines.respond_to?(:child_enemy?) && s.respond_to?(:enemy_id) && MoeLines.child_enemy?(s.enemy_id)
    was_bound = c.instance_variable_get(:@moe_insert_bound)   # after the action before
    hit = c.result && c.result.respond_to?(:hit?) ? c.result.hit? : true
    if k && hit
      c.instance_variable_set(:@moe_insert, k)
      fall = c.dead?
      name = MoeInsert.pic(k, fall)
      MoeInsert.log("#{item.name rescue '?'} on Cecil (#{k}#{fall ? ', she fell' : ''}): " + (name ? "showing #{name}" : "no picture file"))
      moe_show_hrace(name) if name
      moe_insert_fall_text(c, k) if fall && (was_bound || MoeInsert.binding?(item))
    elsif (k0 = c.instance_variable_get(:@moe_insert)) && c.dead? && was_bound
      # she falls while still in it
      name = MoeInsert.pic(k0, true)
      MoeInsert.log("Cecil fell while in it (#{k0}): " + (name ? "showing #{name}" : "no picture file"))
      moe_show_hrace(name) if name
      moe_insert_fall_text(c, k0)
      c.instance_variable_set(:@moe_insert, nil)
    end
    # who holds her (for the picture each turn while she stays bound)
    c.instance_variable_set(:@moe_bind_by, s) if hit && MoeInsert.binding?(item) && MoeInsert.bound?(c)
    # out of it: no longer bound (and not the hit just now)
    c.instance_variable_set(:@moe_insert, nil) unless k && hit || MoeInsert.bound?(c)
    c.instance_variable_set(:@moe_bind_by, nil) unless MoeInsert.bound?(c)
    c.instance_variable_set(:@moe_insert_bound, MoeInsert.bound?(c))
  rescue
    nil
  end
end

#==============================================================================
# Held in a forced bind: at the start of every turn while it lasts, her hit
# picture shows again - the insertion picture when she is held in one, else
# the race picture of the monster holding her. Not for a monster that looks
# like a child (the same rule as the defeat).
#==============================================================================
class Scene_Battle
  if method_defined?(:turn_start)
    alias moe_bound_turn_start turn_start
    def turn_start(*a)
      r = moe_bound_turn_start(*a)
      begin
        moe_bound_turn_cg
      rescue StandardError => __moe_e
        MoeGuard.log(__moe_e, "insert.rb turn_start")
      end
      r
    end
  end

  def moe_bound_turn_cg
    c = MoeInsert.cecil($game_party.members) rescue nil
    return unless c && !c.dead? && MoeInsert.bound?(c)
    by = c.instance_variable_get(:@moe_bind_by)
    return unless by && by.respond_to?(:alive?) && by.alive?
    if defined?(MoeLines) && MoeLines.respond_to?(:child_enemy?) && by.respond_to?(:enemy_id)
      return if MoeLines.child_enemy?(by.enemy_id)
    end
    k = c.instance_variable_get(:@moe_insert)
    pic = k ? MoeInsert.turn_pic(k) : MoeHRace.picture_for(by)
    MoeInsert.log("turn start, Cecil still bound: " + (pic ? "showing #{pic}" : "no picture"))
    moe_show_hrace(pic) if pic
  rescue
    nil
  end
end

#==============================================================================
# Cecil falling to a pleasure attack in a battle (the game's own "climax"
# moment, process_luca_orgasm): her H picture for her progress (face-ero1~5,
# as the defeat) right after it. Not when an insertion picture comes instead
# (cecil vaginal f / anal f), nor when the monster that felled her looks
# like a child (the same rule as the defeat).
#==============================================================================
class Scene_Battle
  if method_defined?(:process_luca_orgasm)
    alias moe_fallcg_process_luca_orgasm process_luca_orgasm
    def process_luca_orgasm(*a)
      r = moe_fallcg_process_luca_orgasm(*a)
      begin
        moe_fall_cg
      rescue StandardError => __moe_e
        MoeGuard.log(__moe_e, "insert.rb process_luca_orgasm")
      end
      r
    end
  end

  def moe_fall_cg
    s = @subject
    if s && s.respond_to?(:enemy?) && s.enemy?
      act = s.current_action
      return if act && act.respond_to?(:item) && MoeInsert.kind(act.item) && MoeInsert.pic(MoeInsert.kind(act.item), true)
      return if defined?(MoeLines) && MoeLines.respond_to?(:child_enemy?) && s.respond_to?(:enemy_id) && MoeLines.child_enemy?(s.enemy_id)
    end
    c = MoeInsert.cecil($game_party.members) rescue nil
    if c && (k = c.instance_variable_get(:@moe_insert)) && c.instance_variable_get(:@moe_insert_bound) && MoeInsert.pic(k, true)
      return   # she was bound in it: its own picture comes after the action
    end
    pic = defined?(MoeDefeatBlack) ? MoeDefeatBlack.ero_pic : nil
    MoeInsert.log("fell to pleasure: " + (pic ? "showing #{pic}" : "no face-ero picture"))
    moe_show_hrace(pic) if pic
  rescue
    nil
  end
end

module BattleManager
  class << self
    if method_defined?(:battle_end)
      alias moe_insert_battle_end battle_end
      def battle_end(*a)
        $game_party.members.each { |m| m.instance_variable_set(:@moe_insert, nil); m.instance_variable_set(:@moe_insert_bound, nil) } rescue nil
        moe_insert_battle_end(*a)
      end
    end
  end
end

#==============================================================================
# The skills turned into insertions show in their names where it goes and
# what goes in (battle, library): "오크 강간【질·남근】", "만티스레이프【항문·산란관】"
#==============================================================================
module MoeInsert
  # what goes into her: a member made by magic unless listed here
  WHAT_DEFAULT = "남근"
  WHAT = {
    "암술" => [3729, 5296, 4642],
    "촉수" => [3617, 3820, 3822, 3827, 3859, 3861, 4038, 4148, 4152, 4161, 4167, 4168,
             4300, 4308, 4460, 4461, 4478, 4482, 5123, 5368,
             5587, 5588, 5589, 5590, 3618, 3671, 3675, 3711, 3821, 3823, 3860, 4149, 4153, 4162, 4163, 4169, 4177, 4178, 4301, 4309, 4479, 4483, 4942, 4945, 4946, 4947, 4950, 5021, 5054, 5055, 5056, 5057, 5062, 5065, 5066, 5121, 5124, 5391, 5436],
    "점액" => [3505, 3682, 3795, 4887, 4911, 5338],
    "기계" => [4459],
    "꼬리" => [3538, 4045, 4091, 4102, 4126, 4669, 5414, 3541, 4046, 4093, 4095, 4127, 4327, 4745, 5416, 5417, 5418],
    "산란관" => [4786, 4787, 4788],
  }
  PLACE = { :vaginal => "질", :anal => "항문" }
  TAG = "【%s·%s】"    # place, what ("" for no tags)

  def self.what(id)
    @what ||= WHAT.each_with_object({}) { |(w, ids), h| ids.each { |i| h[i] = w } }
    USER_WHAT[id] || @what[id] || WHAT_DEFAULT
  end

  def self.tag_for(id, k)
    TAG.to_s.empty? ? "" : format(TAG, PLACE[k], what(id))
  end

  def self.tag_names
    return unless $data_skills
    [[VAGINAL, :vaginal], [ANAL, :anal]].each do |ids, k|
      ids.each do |id|
        t = tag_for(id, k)
        next if t.empty?
        s = $data_skills[id]
        next unless s && s.name.is_a?(String)
        s.name = s.name + t unless s.name.end_with?(t)
      end
    end
  rescue
    nil
  end
end

if defined?(DataManager)
module DataManager
  class << self
    if method_defined?(:load_normal_database)
      alias moe_insert_load_normal_database load_normal_database
      def load_normal_database
        moe_insert_load_normal_database
        begin
          MoeInsert.tag_names
        rescue StandardError => __moe_e
          MoeGuard.log(__moe_e, "insert.rb load_normal_database")
          nil
        end
      end
    end
  end
end
end

#==============================================================================
# Giant insertions: an insertion skill from a giant monster (the game's giant
# category, 37, or giant by its library text) deals double damage to Cecil.
#==============================================================================
module MoeInsert
  GIANT_SKILLS = [3795, 3929, 3930, 4866, 4867, 4989, 4990, 5005, 5006, 5067,
                  5068, 5145, 5146, 5295, 5296,              # vaginal
                  5062, 5065, 5066]                          # anal
  GIANT_ENEMIES = [222, 248, 267, 710, 817, 1222, 1248, 1267, 2222, 2248,
                   2267, 2710, 2817,                         # giant category
                   82, 254, 314, 589, 1082, 1254, 1314, 2254, 2589]   # library text
  GIANT_RATE = 2

  def self.giant_hit?(user, target, item)
    @giant ||= [Hash[GIANT_SKILLS.map { |i| [i, true] }], Hash[GIANT_ENEMIES.map { |i| [i, true] }]]
    (item.is_a?(RPG::Skill) && @giant[0][item.id] &&
      user && user.enemy? && @giant[1][user.enemy_id] &&
      target.actor? && target.respond_to?(:luca?) && target.luca?) ? true : false
  rescue
    false
  end
end

class Game_Battler
  if method_defined?(:make_damage_value)
  alias moe_giant_make_damage_value make_damage_value
  def make_damage_value(user, item, *a)
    r = moe_giant_make_damage_value(user, item, *a)
    begin
      if MoeInsert.giant_hit?(user, self, item)
        res = @result
        k = MoeInsert::GIANT_RATE
        res.hp_damage *= k if res.hp_damage > 0
        res.mp_damage *= k if res.mp_damage > 0
        res.hp_drain *= k if res.hp_drain > 0
        res.mp_drain *= k if res.mp_drain > 0
        MoeInsert.log("#{item.name rescue '?'} from a giant: damage x#{k} (#{res.hp_damage})")
      end
    rescue StandardError => e
      MoeGuard.log(e, "insert giant damage") if defined?(MoeGuard)
    end
    r
  end
  end
end

#==============================================================================
# Defeat events: a "don't show" setting
#   Config > 패배 이벤트 스킵 gets a 4th choice, "보지 않기": every defeat
#   scene is skipped as if already seen (story defeats that the game marks as
#   not skippable still play). The game's own three choices are unchanged.
#==============================================================================
module MoeLoseSkip
  NEVER = 3
  @force = false
  class << self; attr_accessor :force; end

  def self.never?
    $game_system && $game_system.conf[:ls_skip] == NEVER
  rescue
    false
  end

  def self.set_never
    $game_system.conf[:ls_skip] = NEVER
  end

end

# the setting's 4th choice
if defined?(NWConst::Config)
  begin
    d = NWConst::Config::DATA[:ls_skip]
    d << MoeLoseSkip::NEVER if d.is_a?(Array) && !d.include?(MoeLoseSkip::NEVER)
    t = NWConst::Config::DATA_TEXT[:ls_skip]
    if t.is_a?(Hash) && !t.key?(MoeLoseSkip::NEVER)
      t[MoeLoseSkip::NEVER] = { :name => "보지 않기", :help => "패배 씬을 보지 않습니다. (스킵할 수 없는 씬은 제외)" }
    end
  rescue
    nil
  end
end

# "보지 않기": the game's "skip what was seen", with every scene counted as seen
if defined?(Game_Library) && Game_Library.method_defined?(:lose_event_view?)
class Game_Library
  alias moe_lose_lose_event_view? lose_event_view?
  def lose_event_view?(*a)
    MoeLoseSkip.force ? true : moe_lose_lose_event_view?(*a)
  end
end
end

[(BattleManager.singleton_class rescue nil), (Scene_Battle rescue nil)].compact.each do |k|
  next unless k.method_defined?(:change_novel_scene)
  k.class_eval do
    alias_method :moe_lose_change_novel_scene, :change_novel_scene
    def change_novel_scene(*a)
      return moe_lose_change_novel_scene(*a) unless MoeLoseSkip.never?
      $game_system.conf[:ls_skip] = 1
      MoeLoseSkip.force = true
      begin
        moe_lose_change_novel_scene(*a)
      ensure
        MoeLoseSkip.force = false
        $game_system.conf[:ls_skip] = MoeLoseSkip::NEVER
      end
    end
  end
end

#==============================================================================
# Defeat with Config > "패배 씬" off (the default, asked at the start of a new
# game): no defeat scene. Cecil's face-ero picture for her progress is shown for a moment on
# the black screen, then straight on to what follows the scene (Ilias), as the
# game's own "skip" does; no "skip?" question. Scenes of monsters that look
# like children: no picture. Defeats the game marks as not skippable (story
# defeats) still play as before.
#==============================================================================
module MoeQuickDefeat
  PIC_NO = 50
  WAIT   = 120          # frames (2 seconds)
  # by progress, as the defeat scenes had it (face1-3 -> face-ero1, face4 ->
  # face-ero2, face5 -> face-ero3, face6 -> face-ero4, face7 -> face-ero5;
  # a missing file -> the one before, then face-ero)
  def self.pic
    MoeDefeatBlack.ero_pic
  rescue
    nil
  end

  # interp: the novel's interpreter, already sent past the scene by goto_ilias
  def self.show_first(interp, event_id)
    list = interp.instance_variable_get(:@list)
    # only when the game did send it past the scene (fade out, wait 60 first)
    return unless list && list[0] && list[0].code == 221 && list[1] && list[1].code == 230
    child = defined?(MoeLines) && MoeLines.respond_to?(:child_scene?) && MoeLines.child_scene?(event_id.to_i)
    name = child ? nil : pic
    head = []
    if name
      head << RPG::EventCommand.new(231, 0, [PIC_NO, name, 0, 0, 0, 0, 100, 100, 255, 0])
      head << RPG::EventCommand.new(230, 0, [WAIT])
      head << RPG::EventCommand.new(235, 0, [PIC_NO])
    end
    interp.instance_variable_set(:@list, head + list) unless head.empty?
  rescue
    nil
  end
end

[(BattleManager.singleton_class rescue nil), (Scene_Battle rescue nil)].compact.each do |k|
  next unless k.method_defined?(:change_novel_scene)
  k.class_eval do
    alias_method :moe_quick_change_novel_scene, :change_novel_scene
    def change_novel_scene(*a)
      fixed = respond_to?(:no_lose_skip?, true) && no_lose_skip?
      return moe_quick_change_novel_scene(*a) if fixed || !$game_system || MoeDefeatScene.on?
      old = $game_system.conf[:ls_skip]
      $game_system.conf[:ls_skip] = 1          # skip, no question
      MoeLoseSkip.force = true                 # every scene counted as seen
      begin
        moe_lose_change_novel_scene(*a)        # the game's own, past the "never" wrapper
      ensure
        MoeLoseSkip.force = false
        $game_system.conf[:ls_skip] = old
      end
      interp = $game_novel && $game_novel.interpreter
      MoeQuickDefeat.show_first(interp, $game_novel.event_id) if interp
    end
  end
end

#==============================================================================
# Config > "패배 씬": 보기 / 보지 않기 (권장). 보지 않기: the short version
# above. 보기: the game's own defeat scenes, as the game's skip setting says.
# Asked once at the start of a new game (MoeIntro), recommending 보지 않기.
#==============================================================================
class Game_System
  attr_accessor :moe_defeat_asked
end

module MoeDefeatScene
  KEY = :moe_defeat_scene
  ON_TEXT  = "보기"
  OFF_TEXT = "보지 않기 (권장)"

  def self.on?
    $game_system && $game_system.conf[KEY] == true
  rescue
    false
  end

  def self.set(v)
    $game_system.conf[KEY] = v ? true : false
    $game_system.moe_defeat_asked = true
  end

  # the new game's question (event commands)
  def self.question
    c = RPG::EventCommand
    [c.new(101, 0, ["", 0, 0, 2]),
     c.new(401, 0, ["【세실 모드】 전투에서 졌을 때의 패배 씬을 보시겠습니까?"]),
     c.new(401, 0, ["보지 않기를 권장합니다. 세실의 CG만 잠깐 나오고 넘어갑니다."]),
     c.new(401, 0, ["(나중에 설정 > 패배 씬에서 바꿀 수 있습니다)"]),
     c.new(102, 0, [[OFF_TEXT, ON_TEXT], 1]),
     c.new(402, 0, [0, OFF_TEXT]),
     c.new(355, 1, ["MoeDefeatScene.set(false)"]),
     c.new(0, 1, []),
     c.new(402, 0, [1, ON_TEXT]),
     c.new(355, 1, ["MoeDefeatScene.set(true)"]),
     c.new(0, 1, []),
     c.new(404, 0, [])]
  end
end

module NWConst::Config
  if defined?(CONTENTS) && !CONTENTS.any? { |c| c[:key] == MoeDefeatScene::KEY }
    at = CONTENTS.index { |c| c[:key] == :ls_skip }
    item = { :key => MoeDefeatScene::KEY, :name => "패배 씬", :sub => true,
             :help => "【세실 모드】전투 패배 씬 설정입니다. 보지 않기를 권장합니다.\r\n←/→로 선택." }
    at ? CONTENTS.insert(at + 1, item) : CONTENTS.insert(-3, item)
    DATA[MoeDefeatScene::KEY] = [false, true]
    DATA_TEXT[MoeDefeatScene::KEY] = {
      false => { :name => "보지 않기", :help => "패배 씬 대신 세실의 CG만 잠깐 나오고 넘어갑니다. (권장)" },
      true  => { :name => "보기",     :help => "패배 씬을 봅니다. (위의 패배 이벤트 스킵 설정을 따릅니다)" },
    }
    DEFAULT[MoeDefeatScene::KEY] = false
  end
end

class Game_System
  if method_defined?(:conf)
    alias moe_defeat_conf conf
    def conf
      c = moe_defeat_conf
      begin
        c[MoeDefeatScene::KEY] = false if c.is_a?(Hash) && !c.key?(MoeDefeatScene::KEY)
      rescue StandardError => __moe_e
        MoeGuard.log(__moe_e, "lose_skip.rb conf")
      end
      c
    end
  end
end

#==============================================================================
# Temptation scenes and defeat scenes: your own lines, and a switch
#   Config > "빈사 유혹 씬": 보기 / 보지 않기. With 보지 않기 the enemies'
#   temptation events (an enemy near death tempting the hero; common events
#   2001-2999) don't play at all.
#   Lines can be rewritten in text files in Patch/Cecil/Words/ (any .txt
#   there but the skill words and hit messages; the name doesn't matter):
#   temptation scenes (common events 2001-2999), battle defeat scenes
#   (3001-6254), battle fuck events (4071, 6991-7569) and party members'
#   requests (조르기). Two formats, both UTF-8, both may be mixed:
#     [3001] スライム娘                  the common event
#   1) the lines lists (as extracted):
#        13  대사                        line 13 of the scene
#            덧붙인 대사                 a line with no number: added after the line above
#            ---                         (as an added line) a new message box
#        17  ▶ 선택지: 선택1 / 선택2     choices (keep their count)
#   2) the patch format:
#     12|1a2b3c4d| 대사                  a line ("12|| 대사" with no checksum works too)
#     12+|1a2b3c4d| 덧붙인 대사          a line added after line 12 ("---": a new box)
#     17c|9f8e7d6c| 선택1 | 선택2         choices (keep the " | " and their count)
#   A checksum, when given, is the game's own line's: that line is changed
#   only while the game still has that very line. "#" lines are notes.
#   Scenes of monsters that look like children are not rewritten; in Cecil
#   mode they play with their text blank and without their CG pictures.
#==============================================================================
module MoeLines
  SETS = [
    [2001..2999, 2000, "cecil_temptation_lines"],
    [3001..6254, 3000, "cecil_defeat_lines"],
    [4071..4071, nil,  "cecil_bf_lines"],   # battle fuck (BF) events: Sara's,
    [6991..7569, nil,  "cecil_bf_lines"],   # and each BF partner's talk / match / climax / loss / win
    [6255..8499, nil,  "cecil_nedari_lines"], # party members' requests (조르기); those below 6255 are read from it too
  ]
  DIR = MoeHome::ROOT + "Words/"
  # monsters that look like children: their scenes are never rewritten
  CHILD_RACES = %w[요정 요호 妖精 妖狐]
  CHILD_NAME  = /쁘띠|プチ|여동생|妹|미니|ミニ|트윈즈|ツインズ|페어리|フェアリー|꼬마|子鬼|小鬼|임프|インプ|고블린|ゴブリン|픽시|ピクシー|노움|ノーム|제미니|ジェミニ|프린세스|プリンセス|미카엘라쨩|ミカエラちゃん|루시피나쨩|ルシフィナちゃん/

  def self.child_enemy?(eid)
    false
  end

  CHILD_LIB_NAME = /\(소\)|（소）|\(小\)|（小）/
  ADULT_LIB_NAME = /\(대\)|（대）|\(大\)|（大）/

  # Party members' requests (조르기) and other library H scenes: { common event
  # id => true } for characters that look like children, from the game's own
  # H scene library (its character name, and the enemy / actor it stands for)
  def self.library_child_ids
    return @lib_child if @lib_child
    @lib_child = {}
    items = (NWConst::Library::H_SCENE_ITEMS rescue nil)
    return @lib_child unless items.is_a?(Hash)
    items.each_value do |c|
      next unless c.is_a?(Hash)
      name = c[:name].to_s
      cond = c[:condition].is_a?(Hash) ? c[:condition] : {}
      # "(대)" is a character's grown-up form: never censored
      next if name =~ ADULT_LIB_NAME
      child = name =~ CHILD_LIB_NAME || name =~ CHILD_NAME
      child ||= cond[:type] == 3 && child_enemy?(cond[:id])
      child ||= cond[:type] == 2 && child_actor?(cond[:id])
      next unless child
      commons_in(c).each { |i| @lib_child[i] = true }
    end
    @lib_child
  rescue
    @lib_child ||= {}
  end

  # their requests (조르기) and their battle scenes; shared story events stay as they are
  def self.commons_in(h, out = [])
    if h.is_a?(Hash)
      c = h[:common]
      if c.is_a?(Integer) && (h[:name].to_s.start_with?("조르기") || (2001..6254).include?(c))
        out << c
      end
      h.each_value { |v| commons_in(v, out) }
    elsif h.is_a?(Array)
      h.each { |v| commons_in(v, out) }
    end
    out
  end

  def self.child_actor?(aid)
    false
  end

  def self.set_of(ce_id)
    return nil unless ce_id.is_a?(Integer)
    SETS.find { |r, _b, _f| r.include?(ce_id) }
  end

  def self.checksum(text)
    defined?(Zlib) ? "%08x" % Zlib.crc32(text.to_s) : nil
  end

  # which common event a list is (scenes are set up from these lists)
  def self.event_id(list)
    return nil unless $data_common_events
    unless @for.equal?($data_common_events)
      @for = $data_common_events
      @ids = {}
      SETS.each { |r, _b, _f| r.each { |i| e = $data_common_events[i]; @ids[e.list.object_id] = i if e && e.list } }
      library_child_ids.each_key { |i| e = $data_common_events[i]; @ids[e.list.object_id] = i if e && e.list }
      # story common events in your files (any number)
      chunks.each_key { |i| next unless i.is_a?(Integer); e = $data_common_events[i]; @ids[e.list.object_id] = i if e && e.list }
      # common events that show an H CG (story scenes and the like)
      $data_common_events.each_with_index { |e, i| @ids[e.list.object_id] ||= i if e && e.list && MoeStoryEro.cg?(e.list) }
      @maps = {}
      chunks.each_key { |k| @maps[$1.to_i] = true if k.is_a?(String) && k =~ /\AM(\d+):/ }
    end
    @ids[list.object_id]
  rescue
    nil
  end

  # a map event's page: "M<map>:<event>:<page>" (nil: not a map event's page)
  def self.page_key(list, event_id)
    return nil unless event_id.to_i > 0 && $game_map
    ev = $game_map.events[event_id]
    return nil unless ev
    pages = ev.instance_variable_get(:@event).pages
    pi = pages.index { |pg| pg.list.equal?(list) }
    pi ? "M#{$game_map.map_id}:#{event_id}:#{pi + 1}" : nil
  rescue
    nil
  end

  # ... when your files have lines for it
  def self.map_key(list, event_id)
    return nil unless $game_map && @maps && @maps[$game_map.map_id]
    key = page_key(list, event_id)
    key && chunks.key?(key) ? key : nil
  rescue
    nil
  end

  # the files cut into one piece per scene (fast: the big files are only
  # read through once); a scene's lines are worked out when it first plays
  NOT_LINES = %w[cecil_sealed_words.txt]

  # story events whose text is never rewritten (scenes that may involve
  # characters that look like children)
  DENY = [12, 41, 42, 543, 929, 6297, 6893, 6894, 6895, 8182, "M271:25:1", "M378:7:1", "M484:12:1"]

  def self.not_lines?(f)
    b = File.basename(f).downcase
    NOT_LINES.include?(b) || b.start_with?("cecil_hit_messages") || b.start_with?("cecil_battle_words") || b.start_with?("cecil_insert_skills")
  end

  # Which scenes are where: { id => [[file, byte offset, length], ...] }.
  # Only this small index is kept (and cached between runs); a scene's text
  # is read from its file when it first plays, so nothing big is loaded or
  # held in memory (the Words files are tens of MB).
  class Chunks
    KEEP = 64   # scenes' texts kept after reading

    def initialize(index)
      @index = index
      @memo = {}
    end

    def key?(k);       @index.key?(k);        end
    def each_key(&b);  @index.each_key(&b);   end
    def size;          @index.size;           end

    def [](k)
      return nil unless @index.key?(k)
      return @memo[k] if @memo.key?(k)
      @memo.shift if @memo.size >= KEEP
      @memo[k] = read(@index[k])
    end

    def read(parts)
      parts.map do |name, off, len|
        t = File.open(MoeLines::DIR + name, "rb") { |io| io.seek(off); io.read(len) }.to_s.force_encoding("UTF-8")
        t = t[1..-1] if t[0] == "\uFEFF"
        t
      end.join("\n")
    rescue
      nil
    end
  end

  MARK = /^\[(\d+|M\d+:\d+:\d+)\]/n

  def self.chunks
    return @chunks if @chunks
    files = Dir.glob(DIR + "*.txt").sort.reject { |f| not_lines?(f) }
    key = cache_key(files)
    if (c = cache_read(key))
      return @chunks = Chunks.new(c)
    end
    index = {}
    files.each do |f|
      bin = File.open(f, "rb") { |io| io.read }
      next unless bin.dup.force_encoding("UTF-8").valid_encoding?
      bin.force_encoding("ASCII-8BIT")
      marks = []
      bin.scan(MARK) { marks << [Regexp.last_match.begin(0), $1] }
      marks.each_with_index do |(off, id), j|
        len = (marks[j + 1] ? marks[j + 1][0] : bin.size) - off
        id = id =~ /\A\d+\z/ ? id.to_i : id.dup.force_encoding("UTF-8")
        next if DENY.include?(id)
        # a scene may be in two files (a request below 6255 is in the defeat
        # file and the requests file): both are read
        (index[id] ||= []) << [File.basename(f), off, len]
      end
    end
    cache_write(key, index)
    @chunks = Chunks.new(index)
  rescue
    @chunks ||= Chunks.new({})
  end

  # the files cut into scenes, kept between runs: read again only when a
  # file in Words is added, removed or changed (name, size, time)
  CACHE = DIR + "lines.cache"
  CACHE_VERSION = 2   # 2: an index of where each scene is (1 held all the text)

  def self.cache_key(files)
    [CACHE_VERSION, DENY, files.map { |f| [File.basename(f), File.size(f), File.mtime(f).to_i] }]
  rescue
    nil
  end

  def self.cache_read(key)
    return nil unless key && File.file?(CACHE)
    data = Marshal.load(File.open(CACHE, "rb") { |io| io.read })
    data.is_a?(Array) && data[0] == key && data[1].is_a?(Hash) ? data[1] : nil
  rescue Exception
    nil
  end

  def self.cache_write(key, chunks)
    return unless key
    File.open(CACHE, "wb") { |io| io.write(Marshal.dump([key, chunks])) }
  rescue Exception
    nil
  end

  CHOICE_MARK = "▶ 선택지:"

  # { index => [[:line|:choice, checksum or nil, text], ...] } for one scene
  def self.edits_for(id)
    @edits ||= {}
    return @edits[id] if @edits.key?(id)
    out = {}
    adds = {}
    last = nil   # the numbered line an unnumbered line goes after
    add = lambda do |i, sum, t|
      (adds[i] ||= []) << [sum, t] unless (adds[i] || []).include?([sum, t])
    end
    (chunks[id] || "").each_line do |raw|
      line = raw.chomp.sub(/\r\z/, "")
      if line =~ /\A(\d+)(c|\+)?\|([0-9a-f]{8})?\| ?(.*)\z/
        i, kind, sum, t = $1.to_i, $2, $3, $4
        if kind == "+"
          add.call(i, sum, t)
        else
          (out[i] ||= []) << [(kind == "c" ? :choice : :line), sum, t]
        end
        last = nil
      elsif line =~ /\A *(\d+)  (.*)\z/
        i, t = $1.to_i, $2
        if t.start_with?(CHOICE_MARK)
          parts = t[CHOICE_MARK.size..-1].strip.split(" / ", -1)
          (out[i] ||= []) << [:choice, nil, parts.join(" | ")]
          last = nil
        else
          (out[i] ||= []) << [:line, nil, t]
          last = i
        end
      elsif line.strip.empty?
        # a blank line between messages: an unnumbered line after it still
        # follows the line above
      elsif last && line !~ /\A\s*[#=(\[]/
        add.call(last, nil, line.strip)
      else
        last = nil
      end
    end
    @adds ||= {}
    @adds[id] = adds
    @edits[id] = out
  rescue
    {}
  end

  # lines added after a line: { index => [[checksum of that line or nil, text], ...] }
  def self.adds_for(id)
    edits_for(id)
    (@adds && @adds[id]) || {}
  end

  NEW_BOX = "---"

  CENSORED = "검열된 대사입니다"

  # the scene as it is, its text blank (each message: CENSORED): lines empty, choices "……" (same
  # number of choices, so the scene runs its course), its CG pictures left out
  def self.blank(id, list)
    @blank ||= {}
    return @blank[id] if @blank[id]
    out = []
    list.each do |c|
      case c.code
      when 401, 405
        first = out.last && ![401, 405].include?(out.last.code)
        out << RPG::EventCommand.new(c.code, c.indent, [first ? CENSORED : ""])
      when 102
        out << RPG::EventCommand.new(102, c.indent, [c.parameters[0].map { "……" }] + c.parameters[1..-1])
      when 402
        out << RPG::EventCommand.new(402, c.indent, [c.parameters[0], "……"])
      when 231, 232, 233, 234
        next
      else
        out << c
      end
    end
    @blank[id] = out
  rescue
    list
  end

  # library scenes in the defeat range that are not a defeat or temptation
  # (story events, loop events): { common event id => true }. Their id says
  # nothing about an enemy, so only the library decides for them.
  def self.library_story_ids
    return @lib_story if @lib_story
    @lib_story = {}
    walk = lambda do |h|
      if h.is_a?(Hash)
        c = h[:common]
        n = h[:name].to_s
        @lib_story[c] = true if c.is_a?(Integer) && !n.empty? && n !~ /\A(패배|유혹|敗北|誘惑)/
        h.each_value { |v| walk.call(v) }
      elsif h.is_a?(Array)
        h.each { |v| walk.call(v) }
      end
    end
    walk.call(NWConst::Library::H_SCENE_ITEMS) rescue nil
    @lib_story
  rescue
    @lib_story ||= {}
  end

  # the enemy a defeat / temptation scene belongs to, by its id (nil: none)
  def self.offset_child?(id)
    set = set_of(id)
    return false unless set && set[1]
    return false if library_story_ids[id]
    child_enemy?(id - set[1])
  end

  # a scene of a monster that looks like a child (nil: not one)
  def self.child_scene?(id)
    false
  end

  def self.choice_text(c)
    c.parameters[0].join(" | ")
  end

  # the scene's list with your lines (built once per scene)
  def self.rewritten(id, list)
    e = edits_for(id)
    a = adds_for(id)
    return list if (!e || e.empty?) && a.empty?
    @built ||= {}
    return @built[id] if @built[id]
    out = list.dup
    e.each do |idx, cands|
      c = list[idx]
      next unless c
      # the first entry for this line that changes it (a line left as the
      # original in one file does not undo your change in another)
      cands.each do |kind, sum, new|
        if kind == :line && c.code == 401
          old = c.parameters[0].to_s
          next unless old != new
          out[idx] = RPG::EventCommand.new(401, c.indent, [new])
          break
        elsif kind == :choice && c.code == 102
          old = choice_text(c)
          parts = new.split(" | ", -1)
          next unless old != new && parts.size == c.parameters[0].size
          out[idx] = RPG::EventCommand.new(102, c.indent, [parts] + c.parameters[1..-1])
          break
        end
      end
    end
    out = with_adds(list, out, a) unless a.empty?
    @built[id] = out
  rescue
    list
  end

  # new lines after a message line of the original (only when that line is
  # still the original's): each text is one more line of the same message,
  # and "---" starts a new message box like the one the line is in.
  # The message pages on by itself when it runs past the box.
  def self.with_adds(list, out, adds)
    res = []
    head = nil
    out.each_with_index do |c, idx|
      res << c
      orig = list[idx]
      head = orig if orig && orig.code == 101
      add = adds[idx]
      next unless add && orig && orig.code == 401
      sum = checksum(orig.parameters[0].to_s)
      add.each do |k, t|
        next unless k.nil? || k == sum
        if t.strip == NEW_BOX
          res << RPG::EventCommand.new(101, orig.indent, head ? head.parameters.dup : ["", 0, 0, 2])
        else
          res << RPG::EventCommand.new(401, orig.indent, [t])
        end
      end
    end
    res
  end
end

# Battle defeat scenes play on a black screen, lines only: their pictures
# (CGs) and screen tints are left out and the scene's screen is black
module MoeDefeatBlack
  RANGE = 3001..6254
  DROP  = [231, 232, 233, 234, 223, 224]   # show / move / rotate / tint picture, tint screen, flash
  BLACK = [-255, -255, -255, 0]
  # Cecil's own picture shown where the scene would show its CG (ev_...):
  # Patch/Cecil/Pictures/face-ero<N>.png by her face (stage):
  #   face1-3 -> face-ero1, face4 -> face-ero2, face5 -> face-ero3,
  #   face6 -> face-ero4, face7 -> face-ero5
  # A stage with no file of its own uses the one before, then face-ero.png.
  # No file: the screen stays black.
  CG = /\Aev_/i
  ERO = "face-ero"
  ERO_OF_FACE = { 1 => 1, 2 => 1, 3 => 1, 4 => 2, 5 => 3, 6 => 4, 7 => 5 }

  def self.stage
    a = $game_actors && $game_actors[1]
    f = a && a.face_name.to_s =~ /\Aface(\d+)/ ? $1.to_i : 1
    ERO_OF_FACE[f] || (f > 7 ? 5 : 1)
  rescue
    1
  end

  def self.ero_pic(_k = nil)
    names = stage.downto(1).map { |i| "#{ERO}#{i}" } << ERO
    names.find { |n| MoePictureOverride.resolve("Graphics/Pictures/" + n) !~ /\AGraphics\//i }
  rescue
    nil
  end

  # cg: false for scenes of characters that look like children (no picture)
  def self.list(id, list, cg = true)
    @made ||= {}
    pic = ero_pic
    key = [id, list.object_id, cg, pic]
    return @made[key] if @made[key]
    @made.clear if @made.size > 64
    out = []
    list.each do |c|
      if c.code == 231 && cg && pic && c.parameters[1].to_s =~ CG
        out << RPG::EventCommand.new(231, c.indent, [c.parameters[0], pic, 0, 0, 0, 0, 100, 100, 255, 0])
      elsif !DROP.include?(c.code)
        out << c
      end
    end
    @made[key] = out
  end

  # the defeat range, but not Sara's battle fuck (4071): BF has its own pictures
  def self.applies?(id)
    RANGE.include?(id) && !MoeBF.bf?(id)
  end

  def self.black(screen)
    screen.start_tone_change(Tone.new(*BLACK), 0) if screen
    screen.update if screen && screen.respond_to?(:update)
  rescue
    nil
  end
end

# Other scenes with an H CG (story events, map events and the like): when
# Cecil's face-ero picture is there, the scene goes black like the defeat
# scenes and shows only face-ero where its H CG (ev_..._h...) would be; its
# other pictures, tints and flashes are left out, and the screen's tone comes
# back when the scene ends. With no face-ero file the scene is as it was.
# Not for the temptation scenes, the battle fuck events or scenes of
# characters that look like children.
module MoeStoryEro
  HCG  = /\Aev_.*_h/i
  SKIP = [2001..2999, MoeDefeatBlack::RANGE, 4071..4071, 6991..7569]
  DIM   = "MoeStoryEro.dim(self)"
  UNDIM = "MoeStoryEro.undim(self)"

  def self.cg?(list)
    @cg ||= {}
    v = @cg[list.object_id]
    return v unless v.nil?
    @cg.clear if @cg.size > 4096
    @cg[list.object_id] = list.any? { |c| c.code == 231 && c.parameters[1].to_s =~ HCG }
  rescue
    false
  end

  # id: a common event's number or a map page's key
  def self.wanted?(id, list)
    return false if id.nil? || MoeLines::DENY.include?(id)
    return false if id.is_a?(Integer) && (SKIP.any? { |r| r.include?(id) } || MoeLines.child_scene?(id))
    cg?(list) && !MoeDefeatBlack.ero_pic.nil?
  rescue
    false
  end

  # (whether it is wanted is asked first, of the scene's own list)
  def self.list(id, list)
    @made ||= {}
    pic = MoeDefeatBlack.ero_pic
    key = [id, list.object_id, pic]
    return @made[key] if @made[key]
    @made.clear if @made.size > 64
    out = [RPG::EventCommand.new(355, 0, [DIM])]
    list.each_with_index do |c, i|
      case c.code
      when 231
        next unless c.parameters[1].to_s =~ HCG
        out << RPG::EventCommand.new(231, c.indent, [c.parameters[0], pic, 0, 0, 0, 0, 100, 100, 255, 0]) if pic
      when *MoeDefeatBlack::DROP
        next
      when 115   # "exit event processing": the tone comes back first
        out << RPG::EventCommand.new(355, c.indent, [UNDIM]) << c
      when 0
        out << RPG::EventCommand.new(355, c.indent, [UNDIM]) if i == list.size - 1
        out << c
      else
        out << c
      end
    end
    @made[key] = out
  rescue
    list
  end

  def self.screen_of(interp)
    interp.send(:screen)
  rescue
    nil
  end

  def self.dim(interp)
    s = screen_of(interp)
    return unless s
    @saved = s.tone.clone
    s.start_tone_change(Tone.new(*MoeDefeatBlack::BLACK), 0)
  rescue
    nil
  end

  def self.undim(interp)
    s = screen_of(interp)
    return unless s && @saved
    s.start_tone_change(@saved, 0)
    @saved = nil
  rescue
    nil
  end
end

# Battle fuck (BF) events: their own CGs (ev_...) become Cecil's pictures
#   Patch/Cecil/Pictures/BF-1.png, BF-2.png ... : one at random each time a CG
#     would show in the match and its climaxes
#   Patch/Cecil/Pictures/BF-D.png : the loss (敗北) scene; it also shows at
#     the very start of the loss, over the last CG of the match
# With no BF-<number> file the CGs are the game's own; with no BF-D the loss
# uses a random BF-<number> like the rest.
module MoeBF
  RANGES = [4071..4071, 6991..7569]
  CG = /\Aev_/i
  LOSS = "敗北"

  def self.bf?(id)
    id.is_a?(Integer) && RANGES.any? { |r| r.include?(id) }
  end

  def self.pics
    Dir.glob(MoePictureOverride::DIR + "BF-*.*").map { |f| File.basename(f, ".*") }.grep(/\ABF-\d+\z/i).uniq.sort
  rescue
    []
  end

  def self.loss_pic
    MoePictureOverride.resolve("Graphics/Pictures/BF-D") !~ /\AGraphics\//i ? "BF-D" : nil
  rescue
    nil
  end

  def self.name_of(id)
    e = $data_common_events && $data_common_events[id]
    e ? e.name.to_s : ""
  rescue
    ""
  end

  # the picture number the partner's CGs use (from the match / climax events
  # next to this one)
  def self.cg_number(id)
    prefix = name_of(id)[/\A[^：:]+[：:]/]
    return nil unless prefix
    ((id - 9)..(id + 9)).each do |j|
      next if j == id || !name_of(j).start_with?(prefix)
      e = $data_common_events[j]
      c = e && e.list.find { |x| x.code == 231 && x.parameters[1].to_s =~ CG }
      return c.parameters[0] if c
    end
    nil
  rescue
    nil
  end

  EVERY = 3   # message boxes (Enter presses) before the CG changes

  # another BF picture than the one on screen
  def self.other(many, now)
    rest = many.size > 1 ? many - [now] : many
    rest.sample
  end

  # built every time the event runs, so each run picks anew. Outside the
  # loss events the CG changes to another random BF-N every EVERY message
  # boxes (the picture's number and settings kept)
  def self.list(id, list)
    many = pics
    loss = name_of(id).end_with?(LOSS)
    d = loss ? (loss_pic || many.sample) : nil
    return list if many.empty? && d.nil?
    out = []
    shown = nil      # the CG show command now on screen (its parameters)
    boxes = 0        # message boxes since it changed
    if loss && d && (n = cg_number(id))
      out << RPG::EventCommand.new(231, 0, [n, d, 0, 0, 0, 0, 100, 100, 255, 0])
    end
    list.each do |c|
      if c.code == 231 && c.parameters[1].to_s =~ CG && (pic = loss ? d : other(many, shown && shown[1]))
        prm = c.parameters.dup
        prm[1] = pic
        prm[2, 8] = [0, 0, 0, 0, 100, 100, prm[8] || 255, prm[9] || 0]
        out << RPG::EventCommand.new(231, c.indent, prm)
        shown = prm; boxes = 0
      elsif c.code == 235 && shown && c.parameters[0] == shown[0]
        out << c
        shown = nil
      elsif c.code == 101
        if !loss && shown && boxes >= EVERY && !many.empty?
          prm = shown.dup
          prm[1] = other(many, shown[1])
          out << RPG::EventCommand.new(231, c.indent, prm)
          shown = prm; boxes = 0
        end
        out << c
        boxes += 1
      else
        out << c
      end
    end
    out
  rescue
    list
  end
end

module MoeTempt
  KEY = :moe_tempt_scene

  def self.hide?
    $game_system && $game_system.conf[KEY] == false
  rescue
    false
  end
end

module NWConst::Config
  if defined?(CONTENTS) && !CONTENTS.any? { |c| c[:key] == MoeTempt::KEY }
    at = CONTENTS.index { |c| c[:key] == :ls_skip }
    item = { :key => MoeTempt::KEY, :name => "빈사 유혹 씬", :sub => true,
             :help => "【세실 모드】적이 빈사일 때의 유혹 씬(루카의 CG가 나옵니다) 설정입니다.\r\n←/→로 선택." }
    at ? CONTENTS.insert(at + 1, item) : CONTENTS.insert(-3, item)
    DATA[MoeTempt::KEY] = [true, false]
    DATA_TEXT[MoeTempt::KEY] = {
      true  => { :name => "보기",     :help => "빈사 유혹 씬을 봅니다." },
      false => { :name => "보지 않기", :help => "빈사 유혹 씬을 보지 않습니다. (유혹 자체가 일어나지 않습니다)" },
    }
    DEFAULT[MoeTempt::KEY] = true
  end
end

class Game_System
  if method_defined?(:conf)
    alias moe_tempt_conf conf
    def conf
      c = moe_tempt_conf
      begin
        c[MoeTempt::KEY] = true if c.is_a?(Hash) && !c.key?(MoeTempt::KEY)   # saves from before the mod
      rescue StandardError => __moe_e
        MoeGuard.log(__moe_e, "tempt.rb conf")
      end
      c
    end
  end
end

class Game_Interpreter
  alias moe_lines_setup setup
  def setup(list, event_id = 0)
    __moe_a = [list, event_id]
    begin
      if list && !MoeLines.event_id(list)
        orig = list
        if (key = MoeLines.map_key(list, event_id))
          list = MoeLines.rewritten(key, list)
        end
        if event_id.to_i > 0 && MoeStoryEro.cg?(orig)
          pk = key || MoeLines.page_key(orig, event_id)
          list = MoeStoryEro.list(pk, list) if MoeStoryEro.wanted?(pk, orig)
        end
      elsif list && (id = MoeLines.event_id(list))
        if id <= 2999 && MoeTempt.hide?
          list = [RPG::EventCommand.new(0, 0, [])]
        else
          orig = list
          list = MoeLines.rewritten(id, list)
          if MoeBF.bf?(id)
            list = MoeBF.list(id, list)
          elsif MoeDefeatBlack.applies?(id)
            list = MoeDefeatBlack.list(id, list)
          elsif MoeStoryEro.wanted?(id, orig)
            list = MoeStoryEro.list(id, list)
          end
        end
      end
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "tempt.rb setup")
      list, event_id = __moe_a
    end
    moe_lines_setup(list, event_id)
  end
end

if defined?(Game_Novel) && Game_Novel.method_defined?(:setup)
class Game_Novel
  alias moe_black_setup setup
  def setup(event_id)
    moe_black_setup(event_id)
    begin
      MoeDefeatBlack.black(@screen) if MoeDefeatBlack.applies?(event_id.to_i)
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "tempt.rb setup")
      nil
    end
  end
end
end

#==============================================================================
# Stands: which full-body picture a character has
#   Cecil: Patch/Cecil/Pictures/standN(-nude).png by the face tier
#   others (and Cecil without the file): the Library art (NWConst::Library::ACTOR_IMAGE)
#==============================================================================
module MoeStand
  CECIL_ID = 1
  THUMB = 64

  def self.cecil_file(actor)
    return nil unless actor   # any persona (Hakuto = actor 3, dress = 2) wearing a faceN face
    m = actor.face_name.to_s.match(/\Aface(\d+)(-nude)?\z/i)
    return nil unless m
    names = []
    names << "stand#{m[1]}-nude" if m[2]
    names << "stand#{m[1]}"
    names.map { |n| "#{MoeHome::ROOT}Pictures/#{n}.png" }.find { |f| File.file?(f) }
  end

  # [bitmap, own?] - own bitmaps are ours to dispose
  def self.source(actor)
    file = cecil_file(actor)
    return [Bitmap.new(file), true] if file
    return nil unless defined?(NWConst::Library::ACTOR_IMAGE)
    e = NWConst::Library::ACTOR_IMAGE[actor.id]
    return nil unless e.is_a?(Array) && !e[1].to_s.empty?
    [Cache.load_bitmap(e[0].to_s, e[1].to_s, e[2].to_i), false]
  rescue
    nil
  end

  # the part that is not see-through, found on a small copy
  def self.trim(bmp)
    t = Bitmap.new(THUMB, THUMB)
    t.stretch_blt(t.rect, bmp, bmp.rect)
    x0 = THUMB; y0 = THUMB; x1 = -1; y1 = -1
    THUMB.times do |y|
      THUMB.times do |x|
        next unless t.get_pixel(x, y).alpha > 16
        x0 = x if x < x0; x1 = x if x > x1
        y0 = y if y < y0; y1 = y if y > y1
      end
    end
    t.dispose
    return bmp.rect if x1 < 0
    sx = bmp.width.to_f / THUMB; sy = bmp.height.to_f / THUMB
    l = [((x0 - 1) * sx).floor, 0].max; tp = [((y0 - 1) * sy).floor, 0].max
    r = [((x1 + 2) * sx).ceil, bmp.width].min; b = [((y1 + 2) * sy).ceil, bmp.height].min
    Rect.new(l, tp, r - l, b - tp)
  rescue
    bmp.rect
  end

  # the stand shrunk smoothly to fit max_w x max_h (never enlarged); a new
  # bitmap the caller owns, or nil
  def self.fitted(actor, max_w, max_h)
    src, own = source(actor)
    return nil unless src
    part = trim(src)
    scale = [max_w.to_f / part.width, max_h.to_f / part.height, 1.0].min
    w = [(part.width * scale).round, 1].max
    h = [(part.height * scale).round, 1].max
    piece = Bitmap.new(part.width, part.height)
    piece.blt(0, 0, src, part)
    out = scale < 1.0 ? MoeFit.shrink(piece, w, h) : piece
    piece.dispose unless out.equal?(piece)
    # where the stand's pixels come from on disk (for MoeHiRes)
    if own
      out.instance_variable_set(:@moe_hi, [cecil_file(actor), part.x, part.y, scale])
    elsif (t = src.instance_variable_get(:@moe_hi))
      out.instance_variable_set(:@moe_hi, [t[0], t[1] + part.x / t[3], t[2] + part.y / t[3], scale * t[3]])
    end
    src.dispose if own
    out
  rescue
    nil
  end
end

#==============================================================================
# Status screen: the character's full body
#   Behind the windows on the right, seen through them (the windows are made
#   a little see-through while a stand shows). S (the Y button) shows it whole,
#   alone on the screen; S, X/Esc or Enter goes back.
#==============================================================================
module MoeStatusStand
  BACK_MAX_W   = 380     # the stand behind the windows
  BACK_MAX_H   = 472
  VIEW_MAX_W   = 640     # the stand shown alone
  VIEW_MAX_H   = 480
  WINDOW_BACK  = 130     # back opacity of the windows over the stand (0-255)
  STAND_Z      = 150     # over the background (0), under the windows (200)
end

if defined?(Scene_Status) && Scene_Status.method_defined?(:on_actor_change)
class Scene_Status
  alias moe_stand_start start
  def start
    moe_stand_start
    begin
      @moe_stand_vp = Viewport.new
      @moe_stand_vp.z = MoeStatusStand::STAND_Z
      @moe_stand = Sprite.new(@moe_stand_vp)
      @moe_stand_bitmaps = {}
      @moe_view = false
      moe_stand_refresh
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "standalone.rb start")
      nil
    end
  end

  alias moe_stand_terminate terminate
  def terminate
    moe_stand_terminate
    begin
      @moe_stand.dispose if @moe_stand
      @moe_stand_vp.dispose if @moe_stand_vp
      (@moe_stand_bitmaps || {}).each_value { |b| b.dispose if b && !b.disposed? }
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "standalone.rb terminate")
      nil
    end
  end

  alias moe_stand_on_actor_change on_actor_change
  def on_actor_change
    moe_stand_on_actor_change
    begin
      moe_stand_refresh
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "standalone.rb on_actor_change")
      nil
    end
  end

  def moe_stand_bitmap(view)
    key = [@actor.id, @actor.face_name, view]
    return @moe_stand_bitmaps[key] if @moe_stand_bitmaps.key?(key)
    c = MoeStatusStand
    @moe_stand_bitmaps[key] = view ? MoeStand.fitted(@actor, c::VIEW_MAX_W, c::VIEW_MAX_H) :
                                     MoeStand.fitted(@actor, c::BACK_MAX_W, c::BACK_MAX_H)
  end

  def moe_stand_refresh
    return unless @moe_stand && @actor
    bmp = moe_stand_bitmap(@moe_view)
    @moe_stand.bitmap = bmp
    @moe_stand.visible = !bmp.nil?
    return unless bmp
    if @moe_view
      @moe_stand.x = (Graphics.width - bmp.width) / 2
    else
      @moe_stand.x = Graphics.width - bmp.width - 4
    end
    @moe_stand.y = Graphics.height - bmp.height
  rescue
    @moe_stand.visible = false if @moe_stand
  end

  def moe_stand_windows
    instance_variables.map { |v| instance_variable_get(v) }.select { |w| w.is_a?(Window) && !w.disposed? }
  end

  def moe_open_view
    @moe_view = true
    @moe_view_state = moe_stand_windows.map { |w| [w, w.visible, w.respond_to?(:active) ? w.active : nil] }
    @moe_view_state.each { |w, _v, _a| w.visible = false; w.active = false if w.respond_to?(:active=) }
    moe_stand_refresh
  end

  def moe_close_view
    @moe_view = false
    (@moe_view_state || []).each do |w, v, a|
      next if w.disposed?
      w.visible = v
      w.active = a if !a.nil? && w.respond_to?(:active=)
    end
    @moe_view_state = nil
    moe_stand_refresh
  end

  alias moe_stand_update update
  def update
    moe_stand_update
    begin
      moe_stand_tick
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "standalone.rb update")
      nil
    end
  end

  def moe_stand_tick
    return unless @moe_stand
    if @moe_view
      if Input.trigger?(:Y) || Input.trigger?(:B) || Input.trigger?(:C)
        Sound.play_cancel
        moe_close_view
      end
      return
    end
    shown = @moe_stand.visible
    [@main_status_window, @simple_status_window].each do |w|
      w.back_opacity = MoeStatusStand::WINDOW_BACK if w && !w.disposed? && shown
    end
    if shown && Input.trigger?(:Y) &&
       ((@root_command_window && @root_command_window.active) ||
        (@main_status_window && @main_status_window.active))
      Sound.play_ok
      moe_open_view
    end
  rescue
    nil
  end

  alias moe_stand_show_key_text show_key_text
  def show_key_text
    keys = moe_stand_show_key_text
    return keys unless @moe_stand && @moe_stand.visible && !keys.empty?
    keys + ["#{Vocab.key_y}:전신 보기"]
  rescue
    keys
  end
end
end

#==============================================================================
# Messages: Luka's face and name, wherever a message comes from
#   Events already get Cecil's face (Game_Interpreter). Battle lines (skill
#   words, being hit, falling) and other mods that read $game_message (such as
#   Battle_Dialogue) read the face and text straight from Game_Message, so the
#   same replacement is done there: ruka_fc1 -> Cecil's face for the stage,
#   "루카" -> "세실" in the text.
#==============================================================================
module MoeMsgFace
  # Luka's other forms' faces (Hakuto ruka_fc3, dress ruka_fc4, ruka_fc99 ...)
  # in battle lines: Cecil's face for her current form and stage
  def self.current
    a = $game_actors && $game_actors[1]
    f = a && a.face_name.to_s
    f && f =~ /\Aface\d/ ? [f, a.face_index.to_i] : nil
  rescue
    nil
  end

  # asked often (every frame by some windows): the answer is kept for the frame
  def self.swap(name)
    return nil unless name.is_a?(String) && name.start_with?("ruka_fc")
    now = Graphics.respond_to?(:frame_count) ? Graphics.frame_count : nil
    return @last[2] if now && @last && @last[0] == now && @last[1] == name
    r = swap_now(name)
    @last = [now, name, r] if now
    r
  end

  def self.swap_now(name)
    conf = CharacterVisualManager::CONFIG[:portraits][name.to_s]
    return current if conf.nil? && name.to_s =~ /\Aruka_fc\d+\z/
    return nil unless conf
    sel = conf[:replacements].find do |r|
      r[:condition].nil? || CharacterVisualManager.evaluate_condition(r[:condition])
    end
    return nil unless sel
    face = sel[:face].to_s
    return nil if MoePictureOverride.resolve("Graphics/Faces/" + face) =~ /\AGraphics\//i
    [face, Array(sel[:indexes]).first.to_i]
  rescue
    nil
  end
end

class Game_Message
  alias moe_msgface_face_name face_name
  def face_name
    n = moe_msgface_face_name
    s = (MoeMsgFace.swap(n) rescue nil)
    s ? s[0] : n
  end

  alias moe_msgface_face_index face_index
  def face_index
    s = (MoeMsgFace.swap(moe_msgface_face_name) rescue nil)
    s ? s[1] : moe_msgface_face_index
  end

  alias moe_msgface_add add
  def add(text)
    moe_msgface_add(text.is_a?(String) ? (MoeName.convert(text) rescue text) : text)
  end
end

#==============================================================================
# High resolution (experimental)
#   The engine draws at 640x480 only. Pictures that are PNG files in
#   Patch/Cecil/Pictures are also drawn by Windows itself (GDI+) in
#   see-through windows laid over the game window, at the monitor's real
#   resolution, exactly where the game shows them:
#     - faces drawn in windows (messages, menus, status, equip)
#     - pictures (cut-ins, CGs, scene pictures) and the status full view
#   Where a game window lies over such a picture, a hole is left so the game
#   window shows as before. While a picture moves it shows at 640x480 and
#   comes back sharp once it stops. Anything that fails turns this off for
#   the session; the game's own 640x480 drawing is always underneath.
#==============================================================================
module MoeHiRes
  ENABLED   = true
  MIN_ZOOM  = 1.2      # nothing to gain while the window is about 640x480
  MIN_SHOW  = 0.15     # skip a picture when windows cover nearly all of it
  IMAGES    = 6        # PNG files kept loaded

  @windows = {}
  @face_windows = {}
  @sprites = {}
  @note_sprites = {}   # Mod Framework sprites with sharp pictures drawn in them
  @ui_sprites = {}     # every Mod Framework sprite (they cover what lies below)
  @layers = {}
  @pending = {}
  @images = []

  def self.api(dll, name, args, ret = 'i')
    Win32API.new(dll, name, args, ret)
  end

  def self.setup
    return false if @broken || !ENABLED
    return true if @ready
    u = 'user32'; g = 'gdi32'; p = 'gdiplus'
    @GetActiveWindow  = api(u, 'GetActiveWindow', '')
    @GetClassName     = api(u, 'GetClassNameA', 'ipi')
    @FindWindow       = api(u, 'FindWindowA', 'pi')
    @GetClientRect    = api(u, 'GetClientRect', 'ip')
    @ClientToScreen   = api(u, 'ClientToScreen', 'ip')
    @IsIconic         = api(u, 'IsIconic', 'i')
    @CreateWindowEx   = api(u, 'CreateWindowExA', 'ippiiiiiiiii')
    @DestroyWindow    = api(u, 'DestroyWindow', 'i')
    @ShowWindow       = api(u, 'ShowWindow', 'ii')
    @UpdateLayered    = api(u, 'UpdateLayeredWindow', 'iippipipi')
    @CreateCompatDC   = api(g, 'CreateCompatibleDC', 'i')
    @CreateDIBSection = api(g, 'CreateDIBSection', 'ipipii')
    @SelectObject     = api(g, 'SelectObject', 'ii')
    @DeleteObject     = api(g, 'DeleteObject', 'i')
    @DeleteDC         = api(g, 'DeleteDC', 'i')
    @GdipStartup      = api(p, 'GdiplusStartup', 'ppi')
    @GdipLoad         = api(p, 'GdipLoadImageFromFile', 'pp')
    @GdipWidth        = api(p, 'GdipGetImageWidth', 'ip')
    @GdipHeight       = api(p, 'GdipGetImageHeight', 'ip')
    @GdipFlip         = api(p, 'GdipImageRotateFlip', 'ii')
    @GdipFromScan0    = api(p, 'GdipCreateBitmapFromScan0', 'iiiiip')
    @GdipContext      = api(p, 'GdipGetImageGraphicsContext', 'ip')
    @GdipInterp       = api(p, 'GdipSetInterpolationMode', 'ii')
    @GdipPixOffset    = api(p, 'GdipSetPixelOffsetMode', 'ii')
    @GdipCompMode     = api(p, 'GdipSetCompositingMode', 'ii')
    @GdipDraw         = api(p, 'GdipDrawImageRectRectI', 'iiiiiiiiiiiiii')
    @GdipSolidFill    = api(p, 'GdipCreateSolidFill', 'ip')
    @GdipFillRect     = api(p, 'GdipFillRectangleI', 'iiiiii')
    @GdipDelBrush     = api(p, 'GdipDeleteBrush', 'i')
    @GdipDelGraphics  = api(p, 'GdipDeleteGraphics', 'i')
    @GdipDispose      = api(p, 'GdipDisposeImage', 'i')
    @GdipNewAttr      = api(p, 'GdipCreateImageAttributes', 'p')
    @GdipAttrMatrix   = api(p, 'GdipSetImageAttributesColorMatrix', 'iiipii')
    @GdipDelAttr      = api(p, 'GdipDisposeImageAttributes', 'i')
    @GdipClip         = api(p, 'GdipSetClipRectI', 'iiiiii')
    @GdipResetClip    = api(p, 'GdipResetClip', 'i')
    @Rtl              = api('kernel32', 'RtlMoveMemory', 'pii')
    @BadRead          = api('kernel32', 'IsBadReadPtr', 'ii')
    token = [0].pack('L')
    raise "GdiplusStartup" unless @GdipStartup.call(token, [1, 0, 0, 0].pack('L4'), 0) == 0
    @ready = true
  rescue Exception
    @broken = true
    false
  end

  def self.broken!
    @broken = true
    clear_all
  end

  #--------------------------------------------------------------------------
  # what the game shows that can be drawn sharper
  #--------------------------------------------------------------------------
  def self.register_window(w);      @windows[w.object_id] = w;      end
  def self.register_face_window(w); @face_windows[w.object_id] = w; end
  def self.register_sprite(s);      @sprites[s.object_id] = s;      end
  def self.register_note_sprite(s); @note_sprites[s.object_id] = s; end
  def self.register_ui_sprite(s);   @ui_sprites[s.object_id] = s;   end

  def self.live(hash)
    hash.delete_if { |_k, o| o.disposed? }
    hash.values
  end

  # [first, second]: objects without a viewport sort by their own z among the
  # viewports; inside a viewport by their z
  def self.zkey(o)
    vp = o.viewport
    vp ? [vp.z, o.z] : [o.z, nil]
  end

  def self.above?(a, b)   # a drawn over b?
    return a[0] > b[0] if a[0] != b[0]
    return true if a[1].nil? || b[1].nil?
    a[1] >= b[1]
  end

  def self.inter(a, b)
    x0 = [a[0], b[0]].max; y0 = [a[1], b[1]].max
    x1 = [a[0] + a[2], b[0] + b[2]].min; y1 = [a[1] + a[3], b[1] + b[3]].min
    x1 > x0 && y1 > y0 ? [x0, y0, x1 - x0, y1 - y0] : nil
  end

  def self.vp_clip(vp)
    return [0, 0, Graphics.width, Graphics.height] unless vp
    r = vp.rect
    inter([r.x, r.y, r.width, r.height], [0, 0, Graphics.width, Graphics.height])
  end

  def self.vp_shift(vp)
    vp ? [vp.rect.x - vp.ox, vp.rect.y - vp.oy] : [0, 0]
  end

  def self.window_rect(w)
    open = w.openness / 255.0
    h = w.height * open
    sx, sy = vp_shift(w.viewport)
    r = [w.x + sx, w.y + sy + (w.height - h) / 2.0, w.width, h]
    clip = vp_clip(w.viewport)
    clip && inter(r, clip)
  end

  def self.sprite_wants(bright)
    out = []
    live(@sprites).each do |s|
      b = s.bitmap
      next if b.nil? || b.disposed?
      tag = b.instance_variable_get(:@moe_hi)
      op = s.opacity
      op = s.instance_variable_get(:@moe_real_op) || op if op == 0 && s.instance_variable_get(:@moe_hide)   # hidden by us
      next unless tag && s.visible && op > 0 && s.angle == 0 && s.blend_type == 0
      vp = s.viewport
      next if vp && !vp.visible
      sr = s.src_rect
      zx = s.zoom_x; zy = s.zoom_y
      sx, sy = vp_shift(vp)
      d = s.instance_variable_get(:@moe_shake_d)   # shaking: worked out from where it rests
      g = [s.x - (d ? d[0] : 0) - s.ox * zx + sx, s.y - (d ? d[1] : 0) - s.oy * zy + sy, sr.width * zx, sr.height * zy]
      clip = vp_clip(vp)
      vis = clip && inter(g, clip)
      next unless vis
      bx = (vis[0] - g[0]) / zx
      bx = sr.width - bx - vis[2] / zx if s.mirror
      by = (vis[1] - g[1]) / zy
      src = [tag[1] + (sr.x + bx) / tag[3], tag[2] + (sr.y + by) / tag[3],
             vis[2] / zx / tag[3], vis[3] / zy / tag[3]]
      out << [[:sprite, s.object_id], tag[0], s.mirror, src, vis, op * bright, zkey(s), s]
    end
    out
  end

  def self.face_wants(bright)
    out = []
    @face_spots = {}
    live(@face_windows).each do |w|
      c = w.contents
      next if c.nil? || c.disposed?
      faces = c.instance_variable_get(:@moe_faces)
      next if faces.nil? || faces.empty?
      next unless w.visible && w.openness == 255
      vp = w.viewport
      next if vp && !vp.visible
      sx, sy = vp_shift(vp)
      pad = w.padding
      inner = [w.x + sx + pad, w.y + sy + pad, w.width - pad * 2, w.height - pad * 2]
      clip = vp_clip(vp)
      inner = clip && inter(inner, clip)
      next unless inner
      faces.each do |fx, fy, fw, fh, enabled, file, crop|
        g = [w.x + sx + pad + fx - w.ox, w.y + sy + pad + fy - w.oy, fw, fh]
        vis = inter(g, inner)
        next unless vis
        kx = crop[2] / fw.to_f; ky = crop[3] / fh.to_f
        src = [crop[0] + (vis[0] - g[0]) * kx, crop[1] + (vis[1] - g[1]) * ky, vis[2] * kx, vis[3] * ky]
        alpha = w.contents_opacity * (enabled ? 1.0 : 0.5) * bright
        out << [[:face, w.object_id, fx, fy], file, false, src, vis, alpha, zkey(w), w]
        @face_spots[[:face, w.object_id, fx, fy]] = [c, fx, fy, fw, fh]
        # a HUD's face put back under its text (for a fade, or while the
        # sharp one was off) is taken out again now, before the HUD's
        # contents are read to go over the sharp face: read with the blurry
        # face still in them, it was drawn over the sharp one
        if w.instance_variable_get(:@moe_face_overs)
          @face_backups ||= {}
          retake_face([c.object_id, fx, fy])
        end
      end
    end
    out
  end

  # pictures drawn into a Mod Framework sprite's own bitmap
  def self.note_wants(bright)
    out = []
    @note_spots = {}
    live(@note_sprites).each do |s|
      b = s.bitmap
      next if b.nil? || b.disposed?
      notes = b.instance_variable_get(:@moe_faces)
      next if notes.nil? || notes.empty?
      next unless s.visible && s.opacity > 0 && s.angle == 0
      vp = s.viewport
      next if vp && !vp.visible
      shown = sprite_rect(s)
      next unless shown
      sr = s.src_rect; zx = s.zoom_x; zy = s.zoom_y
      notes.each do |fx, fy, fw, fh, enabled, file, src|
        g = [shown[4] + (fx - sr.x) * zx, shown[5] + (fy - sr.y) * zy, fw * zx, fh * zy]
        vis = inter(g, shown[0, 4])
        next unless vis
        kx = src[2] / g[2].to_f; ky = src[3] / g[3].to_f
        part = [src[0] + (vis[0] - g[0]) * kx, src[1] + (vis[1] - g[1]) * ky, vis[2] * kx, vis[3] * ky]
        alpha = s.opacity * (enabled ? 1.0 : 0.5) * bright
        out << [[:note, s.object_id, fx, fy], file, false, part, vis, alpha, zkey(s), s]
        @note_spots[[:note, s.object_id, fx, fy]] = b
      end
    end
    out
  end

  # where a sprite shows on the screen: [x, y, w, h (clipped), left, top (unclipped)]
  def self.sprite_rect(s)
    sr = s.src_rect
    sx, sy = vp_shift(s.viewport)
    left = s.x - s.ox * s.zoom_x + sx; top = s.y - s.oy * s.zoom_y + sy
    g = [left, top, sr.width * s.zoom_x, sr.height * s.zoom_y]
    clip = vp_clip(s.viewport)
    r = clip && inter(g, clip)
    r && r + [left, top]
  end

  #--------------------------------------------------------------------------
  # each frame
  #--------------------------------------------------------------------------
  def self.update
    return if @broken || !ENABLED
    return clear_all if @sprites.empty? && @face_windows.empty? && @note_sprites.empty? && @layers.empty?
    bright = Graphics.brightness / 255.0
    wants = sprite_wants(bright) + face_wants(bright) + note_wants(bright)
    if wants.empty?                     # nothing sharp on this screen: no work, no system calls
      return if @layers.empty? && (@face_backups.nil? || @face_backups.empty?) && (@swapped.nil? || @swapped.empty?)
      return clear_all
    end
    return unless setup
    hwnd = game_window
    return clear_all if hwnd == 0 || @IsIconic.call(hwnd) != 0
    cx, cy, cw, ch = client(hwnd)
    k = [cw.to_f / Graphics.width, ch.to_f / Graphics.height].min
    return clear_all if k < MIN_ZOOM
    ox = cx + (cw - Graphics.width * k) / 2.0
    oy = cy + (ch - Graphics.height * k) / 2.0
    wins = live(@windows).select { |w| w.visible && w.openness > 0 && (!w.viewport || w.viewport.visible) }
    uis = live(@ui_sprites).select { |u| u.visible && u.opacity > 0 && u.bitmap && !u.bitmap.disposed? && (!u.viewport || u.viewport.visible) }
    seen = {}
    shown = {}
    wants.each do |key, file, mirror, src, vis, alpha, z, owner|
      comp = owner.is_a?(Sprite) && owner.instance_variable_get(:@moe_composite) && mem_ok?
      overs = []
      x0 = (ox + vis[0] * k).round; y0 = (oy + vis[1] * k).round
      x1 = (ox + (vis[0] + vis[2]) * k).round; y1 = (oy + (vis[1] + vis[3]) * k).round
      w = x1 - x0; h = y1 - y0
      next if w <= 0 || h <= 0
      holes = []; covered = 0
      # Cecil's pictures in a battle (cut-ins, race CGs, any other): whole,
      # over the battle windows and HUDs (no holes cut for them, which cut
      # her pictures right after they showed)
      whole = key[0] == :sprite && MoeHiRes.in_battle?
      # a face whose window draws its own text over it (HUDs: name, gauges):
      # that window's contents go over the sharp face
      if key[0] == :face && owner.instance_variable_get(:@moe_face_overs) && mem_ok?
        bits, _at = contents_bits(owner, vis, k, ox, oy, x0, y0, owner.contents_opacity)
        overs << bits if bits
      end
      wins.each do |win|
        next if whole
        next if win.equal?(owner) || !above?(zkey(win), z)
        r = window_rect(win)
        r = r && inter(r, vis)
        next unless r
        if comp && (ops = window_overs(win, vis, k, ox, oy, x0, y0))
          overs.concat(ops)
          next
        end
        hx = (ox + r[0] * k).round - x0; hy = (oy + r[1] * k).round - y0
        hw = (ox + (r[0] + r[2]) * k).round - x0 - hx; hh = (oy + (r[1] + r[3]) * k).round - y0 - hy
        holes << [hx, hy, hw, hh]
        covered += r[2] * r[3]
      end
      uis.each do |u|
        next if whole
        next if u.equal?(owner) || zkey(u) == z || !above?(zkey(u), z)
        r = sprite_rect(u)
        r = r && inter(r[0, 4], vis)
        next unless r
        hx = (ox + r[0] * k).round - x0; hy = (oy + r[1] * k).round - y0
        hw = (ox + (r[0] + r[2]) * k).round - x0 - hx; hh = (oy + (r[1] + r[3]) * k).round - y0 - hy
        holes << [hx, hy, hw, hh]
        covered += r[2] * r[3]
      end
      next if covered > vis[2] * vis[3] * (1 - MIN_SHOW)
      seen[key] = true
      holes.concat(overs.select { |o| o[0] == :hole }.map { |o| o[1, 4] })
      overs.reject! { |o| o[0] == :hole }
      # shaking (MoeShake): the window only moves, nothing drawn again (size
      # and holes worked out from where it rests)
      if key[0] == :sprite && (d = owner.instance_variable_get(:@moe_shake_d))
        x0 += (d[0] * k).round; y0 += (d[1] * k).round
      end
      sig = [file, mirror, src.map { |v| v.round }, w, h, holes, overs.map { |o| o[0] == :bits ? o[2..-1] : o }]   # (not the address; the checksum stays: it was dropped with it, so a window's new text never showed)
      a = [[alpha.round, 0].max, 255].min
      layer = @layers[key]
      a = 0 if @preparing
      if layer && layer[:sig] == sig
        place(layer, x0, y0, a)
        shown[key[1]] = true if key[0] == :sprite && a > 0
        shown[key] = true if (key[0] == :face || key[0] == :note) && a > 0
      elsif layer.nil? || @pending[key] == sig || @preparing ||
            (key[0] == :face && owner.instance_variable_get(:@moe_face_overs))
        # (a HUD face changes with the HUD's own text, which never moves: made
        # again at once, or its blurry face would come back while it waits)
        # shown sharp at once the first time (a screen just opened); after a
        # change, it waits one frame to see whether it is still moving
        @pending.delete(key)
        destroy(layer) if layer
        @layers[key] = render(file, mirror, src, w, h, holes, x0, y0, a, hwnd, sig, overs)
        shown[key[1]] = true if key[0] == :sprite && a > 0
        shown[key] = true if (key[0] == :face || key[0] == :note) && a > 0
      else
        @pending[key] = sig
        place(layer, layer[:x], layer[:y], 0) if layer
      end
    end
    @layers.keys.each { |key| destroy(@layers.delete(key)) unless seen[key] }
    @pending.keys.each { |key| @pending.delete(key) unless seen[key] }
    # a picture drawn sharp hides the game's own blurry copy under it (its
    # see-through edges showed the copy); shown again whenever the sharp one is not
    live(@sprites).each do |sp|
      hide = shown[sp.object_id] ? true : false
      sp.instance_variable_set(:@moe_hide, hide)
      next unless sp.instance_variable_get(:@moe_composite)   # ours: hidden by its opacity here
      if hide
        sp.instance_variable_set(:@moe_real_op, sp.opacity) if sp.opacity > 0
        sp.opacity = 0
      elsif sp.opacity == 0 && (op = sp.instance_variable_get(:@moe_real_op))
        sp.opacity = op
      end
    end
    faces_shown(shown)
    notes_shown(shown)
  rescue Exception
    broken!
  end

  # a cut-in of Cecil's (MoeFit::CUTIN) shown in a battle
  # the race CGs too (<race> h attack a/b, <race> h hit / a / b): shown whole
  RACE_CG = /\A[a-z]+ h (attack [ab]|hit( [ab])?)\z/i

  def self.in_battle?
    return true if $game_party && $game_party.respond_to?(:in_battle) && $game_party.in_battle
    defined?(Scene_Battle) && defined?(SceneManager) && SceneManager.scene.is_a?(Scene_Battle) ? true : false
  rescue
    false
  end

  def self.battle_cutin?(file)
    name = File.basename(file.to_s, ".*")
    return false unless (defined?(MoeFit) && MoeFit.cutin?(name)) || name =~ RACE_CG
    return true if $game_party && $game_party.respond_to?(:in_battle) && $game_party.in_battle
    defined?(Scene_Battle) && defined?(SceneManager) && SceneManager.scene.is_a?(Scene_Battle) ? true : false
  rescue
    false
  end

  def self.hiding?
    !@broken && ENABLED
  end

  # the game's own copies shown again at once (before a screen is frozen for
  # a fade, and when the sharp layers go away)
  def self.unhide_all
    restore_faces
    restore_notes
    live(@sprites).each do |sp|
      next unless sp.instance_variable_get(:@moe_hide)
      sp.instance_variable_set(:@moe_hide, false)
      op = sp.instance_variable_get(:@moe_real_op)
      sp.opacity = op if op
    end
  rescue Exception
    nil
  end

  #--------------------------------------------------------------------------
  # Windows over the status stand: drawn into its sharp layer (the window's
  # back as a tint, its contents on top), so the stand can be sharp under
  # them; only the window's frame is left to the game. Needs the contents'
  # pixels, read from the game's memory, checked once to be where expected.
  #--------------------------------------------------------------------------
  FRAME = 4   # game pixels along a window's edge left to the game (its frame)
  CRC_FRAMES = 6   # how often a window's contents are checked for changes

  def self.read(addr, n)
    return nil if addr.nil? || addr <= 0 || @BadRead.call(addr, n) != 0
    buf = "\0" * n
    @Rtl.call(buf, addr, n)
    buf
  end

  def self.pixels(bmp)
    a = read(bmp.__id__ * 2 + 16, 4) or return nil
    a = read(a.unpack('L')[0] + 8, 4) or return nil
    a = read(a.unpack('L')[0] + 16, 4) or return nil
    p = a.unpack('L')[0]
    p > 0 && @BadRead.call(p, bmp.width * bmp.height * 4) == 0 ? p : nil
  rescue Exception
    nil
  end

  def self.mem_ok?
    return @mem_ok unless @mem_ok.nil?
    @mem_ok = false
    b = Bitmap.new(3, 2)
    b.set_pixel(1, 0, Color.new(10, 20, 30, 40))
    p = pixels(b)
    d = p && read(p, 24)
    # rows are kept bottom first: the top row's second pixel at byte 12 + 4, as B, G, R, A
    @mem_ok = !d.nil? && d[16, 4].unpack('C4') == [30, 20, 10, 40]
    b.dispose
    @mem_ok
  rescue Exception
    @mem_ok = false
  end

  def self.matrix_attr(m)
    out = [0].pack('L')
    return 0 unless @GdipNewAttr.call(out) == 0
    attr = out.unpack('L')[0]
    @GdipAttrMatrix.call(attr, 0, 1, m.pack('f25'), 0, 0)
    attr
  end

  def self.skin_color(skin)
    @skins ||= {}
    @skins[skin.object_id] ||= begin
      t = [0, 0, 0, 0]; n = 0
      [8, 24, 40, 56].each { |sx| [8, 24, 40, 56].each { |sy| c = skin.get_pixel(sx, sy); t[0] += c.red; t[1] += c.green; t[2] += c.blue; t[3] += c.alpha; n += 1 } }
      t.map { |v| v / n.to_f }
    end
  end

  # the window's contents (text, gauges...) laid over a layer, as an op
  # (nil when nothing of them lies in vis); also where the contents start
  def self.contents_bits(win, vis, k, ox, oy, x0, y0, opacity)
    c = win.contents
    return [nil, nil] if c.nil? || c.disposed?
    ptr = pixels(c) or return [nil, nil]
    sx, sy = vp_shift(win.viewport)
    wr = [win.x + sx, win.y + sy, win.width, win.height]
    lr = lambda { |r| x = (ox + r[0] * k).round - x0; y = (oy + r[1] * k).round - y0
                      [x, y, (ox + (r[0] + r[2]) * k).round - x0 - x, (oy + (r[1] + r[3]) * k).round - y0 - y] }
    pad = win.padding
    pb = win.respond_to?(:padding_bottom) ? win.padding_bottom : pad
    at = [wr[0] + pad - win.ox, wr[1] + pad - win.oy, c.width, c.height]
    inner = inter([wr[0] + pad, wr[1] + pad, wr[2] - pad * 2, wr[3] - pad - pb], vis)
    return [nil, at] unless inner
    d = lr.call(at); cl = lr.call(inner)
    # the contents' checksum, worked out every few frames (reading them is the costly part)
    @crcs ||= {}
    ck = @crcs[win.object_id]
    now = Graphics.frame_count
    if ck && ck[0].equal?(c) && ck[1] == ptr && now - ck[2] < CRC_FRAMES && now >= ck[2]
      crc = ck[3]
    else
      data = read(ptr, c.width * c.height * 4).to_s
      crc = defined?(Zlib) ? Zlib.crc32(data) : data.hash
      @crcs.delete_if { |id, v| v[0].disposed? } if @crcs.size > 32
      @crcs[win.object_id] = [c, ptr, now, crc]
    end
    [[:bits, ptr, c.width, c.height] + d + cl + [opacity, crc], at]
  rescue Exception
    [nil, nil]
  end

  # what a window over the stand adds to its layer, or nil to leave a hole
  def self.window_overs(win, vis, k, ox, oy, x0, y0)
    return nil unless win.openness == 255 && win.visible && win.windowskin && !win.windowskin.disposed?
    c = win.contents
    return nil if c.nil? || c.disposed?
    ptr = pixels(c) or return nil
    sx, sy = vp_shift(win.viewport)
    wr = [win.x + sx, win.y + sy, win.width, win.height]
    lr = lambda { |r| x = (ox + r[0] * k).round - x0; y = (oy + r[1] * k).round - y0
                      [x, y, (ox + (r[0] + r[2]) * k).round - x0 - x, (oy + (r[1] + r[3]) * k).round - y0 - y] }
    ops = []
    # back: skin's color through the window's tone, at its back opacity
    sr, sg, sb, sa = skin_color(win.windowskin)
    tone = win.tone
    t = sa / 255.0 * win.back_opacity / 255.0 * win.opacity / 255.0
    col = [sr + tone.red, sg + tone.green, sb + tone.blue].map { |v| [[v, 0].max, 255].min / 255.0 }
    back = inter([wr[0] + 2, wr[1] + 2, wr[2] - 4, wr[3] - 4], vis)
    ops << ([:tint] + lr.call(back) + col + [t]) if back && t > 0
    # contents, inside the padding, as the window scrolls them
    bits, at = contents_bits(win, vis, k, ox, oy, x0, y0, win.contents_opacity * win.opacity / 255)
    ops << bits if bits
    # the frame stays the game's
    [[wr[0], wr[1], wr[2], FRAME], [wr[0], wr[1] + wr[3] - FRAME, wr[2], FRAME],
     [wr[0], wr[1], FRAME, wr[3]], [wr[0] + wr[2] - FRAME, wr[1], FRAME, wr[3]]].each do |f|
      f = inter(f, vis)
      ops << ([:hole] + lr.call(f)) if f
    end
    # sharp faces in it have layers of their own
    (c.instance_variable_get(:@moe_faces) || []).each do |fx, fy, fw, fh|
      f = inter([at ? at[0] + fx : 0, at ? at[1] + fy : 0, fw, fh], vis) if at
      ops << ([:hole] + lr.call(f)) if f
    end
    ops
  rescue Exception
    nil
  end

  #--------------------------------------------------------------------------
  # faces: the game's blurry copy cleared from the window while the sharp one
  # shows, put back when it goes
  #--------------------------------------------------------------------------
  def self.faces_shown(shown)
    @face_backups ||= {}
    (@face_spots || {}).each do |key, (c, fx, fy, fw, fh)|
      id = [c.object_id, fx, fy]
      if shown[key]
        next if @face_backups[id] || c.disposed?
        next if retake_face(id)
        b = Bitmap.new(fw, fh)
        b.blt(0, 0, c, Rect.new(fx, fy, fw, fh))
        @face_backups[id] = [c, b, fx, fy]
        c.moe_hires_raw_clear_rect(fx, fy, fw, fh)
      end
    end
    @face_backups.keys.each do |id|
      c, b, fx, fy, _u = @face_backups[id]
      spot = (@face_spots || {}).find { |key, v| v[0].equal?(c) && v[1] == fx && v[2] == fy }
      next if spot && shown[spot[0]]
      put_face_back(id)
    end
  rescue Exception
    nil
  end

  def self.put_face_back(id)
    c, b, fx, fy, under = @face_backups.delete(id)
    if c && !c.disposed? && b && !b.disposed?
      if under
        # what the window drew over the face since (name, gauges) stays on
        # top; both kept apart, to take the face out again later
        top = Bitmap.new(b.width, b.height)
        top.blt(0, 0, c, Rect.new(fx, fy, b.width, b.height))
        c.blt(fx, fy, b, b.rect)
        c.blt(fx, fy, top, top.rect)
        (@face_under ||= {})[id] = [c, b, top, fx, fy]
        return
      end
      c.blt(fx, fy, b, b.rect)
    end
    b.dispose if b && !b.disposed?
  end

  # a face put back under the window's drawing, taken out again (nil: none)
  def self.retake_face(id)
    c, b, top, fx, fy = (@face_under || {}).delete(id)
    return false unless c
    if c.disposed? || b.disposed?
      top.dispose unless top.disposed?
      return false
    end
    c.moe_hires_raw_clear_rect(fx, fy, b.width, b.height)
    c.blt(fx, fy, top, top.rect)
    top.dispose
    @face_backups[id] = [c, b, fx, fy, true]
    true
  end

  # a face taken out of its window right as it was drawn (before the window
  # wrote anything over it), kept to go back under the window's later drawing
  # whenever the sharp one is not shown
  def self.keep_face(c, fx, fy, fw, fh)
    @face_backups ||= {}
    id = [c.object_id, fx, fy]
    old = @face_backups.delete(id)
    old[1].dispose if old && old[1] && !old[1].disposed?
    b = Bitmap.new(fw, fh)
    b.blt(0, 0, c, Rect.new(fx, fy, fw, fh))
    @face_backups[id] = [c, b, fx, fy, true]
    c.moe_hires_raw_clear_rect(fx, fy, fw, fh)
  rescue Exception
    nil
  end

  # framework pictures: the copy kept from before the picture was drawn goes
  # in while the sharp one shows, the drawn one comes back after
  def self.notes_shown(shown)
    @swapped ||= []
    (@note_spots || {}).each do |key, b|
      next unless shown[key] && !b.disposed?
      f = (b.instance_variable_get(:@moe_faces) || []).find { |n| n[0] == key[2] && n[1] == key[3] }
      next unless f && f[8] && f[9] && !f[10]
      swap_note(b, f, f[8])
      f[10] = true
      @swapped << [b, f]
    end
    @swapped.reject! do |b, f|
      listed = !b.disposed? && (b.instance_variable_get(:@moe_faces) || []).any? { |n| n.equal?(f) }
      keep = listed && f[10] && (@note_spots || {}).any? { |k, bb| bb.equal?(b) && k[2] == f[0] && k[3] == f[1] && shown[k] }
      unless keep
        swap_note(b, f, f[9]) if listed && f[10]
        f[10] = false
      end
      !keep
    end
  rescue Exception
    nil
  end

  def self.swap_note(b, f, pic)
    return if pic.nil? || pic.disposed?
    b.moe_hires_raw_clear_rect(f[0], f[1], pic.width, pic.height)
    b.blt(f[0], f[1], pic, pic.rect)
  end

  def self.restore_notes
    (@swapped || []).each do |b, f|
      swap_note(b, f, f[9]) if !b.disposed? && f[10]
      f[10] = false
    end
    @swapped = []
  rescue Exception
    nil
  end

  def self.restore_faces
    (@face_backups || {}).keys.each { |id| put_face_back(id) }
  end

  # the window drew anew there: the copy kept is old
  def self.forget_faces(bmp, rect = nil)
    (@face_under || {}).keys.each do |id|
      c, b, top, fx, fy = @face_under[id]
      next unless c.equal?(bmp)
      next if rect && !inter([fx, fy, b.width, b.height], rect)
      @face_under.delete(id)
      b.dispose unless b.disposed?
      top.dispose unless top.disposed?
    end
    return unless @face_backups
    @face_backups.keys.each do |id|
      c, b, fx, fy = @face_backups[id]
      next unless c.equal?(bmp)
      next if rect && !inter([fx, fy, b.width, b.height], rect)
      @face_backups.delete(id)
      b.dispose unless b.disposed?
    end
  end

  def self.clear_all
    unhide_all
    @layers.each_value { |l| destroy(l) }
    @layers.clear
    @pending.clear
    nil
  end

  #--------------------------------------------------------------------------
  # Windows side
  #--------------------------------------------------------------------------
  def self.game_window
    hwnd = @GetActiveWindow.call
    name = "\0" * 64
    if hwnd != 0 && @GetClassName.call(hwnd, name, 64) > 0 && name.split("\0")[0] == 'RGSS Player'
      return @hwnd = hwnd
    end
    @hwnd ||= @FindWindow.call('RGSS Player', 0)
  end

  def self.client(hwnd)
    r = [0, 0, 0, 0].pack('l4')
    @GetClientRect.call(hwnd, r)
    _, _, w, h = r.unpack('l4')
    pt = [0, 0].pack('l2')
    @ClientToScreen.call(hwnd, pt)
    x, y = pt.unpack('l2')
    [x, y, w, h]
  end

  def self.image(file, mirror)
    found = @images.find { |i| i[0] == file && i[1] == mirror }
    if found
      @images.delete(found); @images.push(found)
      return found
    end
    wpath = (file.to_s.encode('UTF-16LE') + "\0".encode('UTF-16LE')).force_encoding('ASCII-8BIT')
    out = [0].pack('L')
    raise "load #{file}" unless @GdipLoad.call(wpath, out) == 0
    img = out.unpack('L')[0]
    @GdipFlip.call(img, 4) if mirror                           # RotateNoneFlipX
    wv = [0].pack('L'); hv = [0].pack('L')
    @GdipWidth.call(img, wv); @GdipHeight.call(img, hv)
    entry = [file, mirror, img, wv.unpack('L')[0], hv.unpack('L')[0]]
    @images.push(entry)
    while @images.size > IMAGES
      @GdipDispose.call(@images.shift[2])
    end
    entry
  end

  def self.render(file, mirror, src, w, h, holes, x, y, alpha, owner, sig, overs = [])
    _, _, img, iw, ih = image(file, mirror)
    sx, sy, sw, sh = src
    sx = iw - sx - sw if mirror
    # the part of src that lies in the file, and where it goes
    cx0 = [sx, 0].max; cy0 = [sy, 0].max
    cx1 = [sx + sw, iw].min; cy1 = [sy + sh, ih].min
    layer = { :sig => sig, :w => w, :h => h }
    bmi = [40, w, -h, 1, 32, 0, 0, 0, 0, 0, 0].pack('LllSSLLllLL')
    bits = [0].pack('L')
    dib = @CreateDIBSection.call(0, bmi, 0, bits, 0, 0)
    raise "dib" if dib == 0
    layer[:dib] = dib
    out = [0].pack('L')
    raise "scan0" unless @GdipFromScan0.call(w, h, w * 4, 0x000E200B, bits.unpack('L')[0], out) == 0
    canvas = out.unpack('L')[0]
    out = [0].pack('L')
    if @GdipContext.call(canvas, out) == 0
      gr = out.unpack('L')[0]
      if cx1 > cx0 && cy1 > cy0
        dx0 = ((cx0 - sx) / sw * w).round; dy0 = ((cy0 - sy) / sh * h).round
        dx1 = ((cx1 - sx) / sw * w).round; dy1 = ((cy1 - sy) / sh * h).round
        @GdipInterp.call(gr, 7)          # high quality bicubic
        @GdipPixOffset.call(gr, 4)       # high quality
        @GdipDraw.call(gr, img, dx0, dy0, dx1 - dx0, dy1 - dy0,
                       cx0.round, cy0.round, (cx1 - cx0).round, (cy1 - cy0).round, 2, 0, 0, 0)
        overs.each do |o|
          case o[0]
          when :tint   # the window's back over the picture: the picture drawn again, tinted, inside the window
            _, rx, ry, rw, rh, cr, cg, cb, t = o
            attr = matrix_attr([1 - t, 0, 0, 0, 0, 0, 1 - t, 0, 0, 0, 0, 0, 1 - t, 0, 0, 0, 0, 0, 1, 0, cr * t, cg * t, cb * t, 0, 1])
            @GdipClip.call(gr, rx, ry, rw, rh, 0)
            @GdipCompMode.call(gr, 1)
            @GdipDraw.call(gr, img, dx0, dy0, dx1 - dx0, dy1 - dy0,
                           cx0.round, cy0.round, (cx1 - cx0).round, (cy1 - cy0).round, 2, attr, 0, 0)
            @GdipCompMode.call(gr, 0)
            @GdipResetClip.call(gr)
            @GdipDelAttr.call(attr)
          end
        end
      end
      overs.each do |o|
        next unless o[0] == :bits   # the window's text and pictures over it
        _, ptr, bw, bh, ddx, ddy, ddw, ddh, rx, ry, rw, rh, op, _crc = o
        out2 = [0].pack('L')
        next unless @GdipFromScan0.call(bw, bh, -bw * 4, 0x0026200A, ptr + (bh - 1) * bw * 4, out2) == 0
        cimg = out2.unpack('L')[0]
        attr = op < 255 ? matrix_attr([1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, op / 255.0, 0, 0, 0, 0, 0, 1]) : 0
        @GdipClip.call(gr, rx, ry, rw, rh, 0)
        @GdipInterp.call(gr, 6)          # high quality bilinear, like the game window's own scaling
        @GdipDraw.call(gr, cimg, ddx, ddy, ddw, ddh, 0, 0, bw, bh, 2, attr, 0, 0)
        @GdipResetClip.call(gr)
        @GdipDelAttr.call(attr) if attr != 0
        @GdipDispose.call(cimg)
      end
      unless holes.empty?
        @GdipCompMode.call(gr, 1)        # source copy: holes become see-through
        bo = [0].pack('L')
        if @GdipSolidFill.call(0, bo) == 0
          br = bo.unpack('L')[0]
          holes.each { |hx, hy, hw, hh| @GdipFillRect.call(gr, br, hx, hy, hw, hh) }
          @GdipDelBrush.call(br)
        end
      end
      @GdipDelGraphics.call(gr)
    end
    @GdipDispose.call(canvas)
    dc = @CreateCompatDC.call(0)
    layer[:dc] = dc
    layer[:old] = @SelectObject.call(dc, dib)
    ex = 0x00080000 | 0x00000020 | 0x00000080 | 0x08000000   # layered, click-through, tool, no-activate
    win = @CreateWindowEx.call(ex, 'Static', '', 0x80000000, x, y, w, h, owner, 0, 0, 0)
    raise "window" if win == 0
    layer[:win] = win
    layer[:x] = x; layer[:y] = y; layer[:a] = alpha
    @UpdateLayered.call(win, 0, [x, y].pack('l2'), [w, h].pack('l2'), dc, [0, 0].pack('l2'), 0,
                        [0, 0, alpha, 1].pack('C4'), 2)
    @ShowWindow.call(win, 8)                                    # show, no activate
    layer
  rescue Exception
    destroy(layer) if layer
    raise
  end

  def self.place(layer, x, y, alpha)
    return if layer[:x] == x && layer[:y] == y && layer[:a] == alpha
    layer[:x] = x; layer[:y] = y; layer[:a] = alpha
    @UpdateLayered.call(layer[:win], 0, [x, y].pack('l2'), [layer[:w], layer[:h]].pack('l2'), layer[:dc],
                        [0, 0].pack('l2'), 0, [0, 0, alpha, 1].pack('C4'), 2)
  end

  def self.destroy(layer)
    return unless layer
    @DestroyWindow.call(layer[:win]) if layer[:win]
    if layer[:dc]
      @SelectObject.call(layer[:dc], layer[:old]) if layer[:old]
      @DeleteDC.call(layer[:dc])
    end
    @DeleteObject.call(layer[:dib]) if layer[:dib]
  rescue Exception
    @broken = true
  end

  # hide everything at once (a screen change is about to be frozen)
  # Before a screen fades in: the new screen's sharp pictures are made now,
  # hidden, so they only need showing once the fade is over (the game does
  # nothing else while it fades).
  def self.prepare
    @preparing = true
    update
  ensure
    @preparing = false
  end

  def self.hide_all
    unhide_all
    @layers.each_value { |l| place(l, l[:x], l[:y], 0) }
  rescue Exception
    broken!
  end
end

#==============================================================================
# hooks
#==============================================================================
if Graphics.respond_to?(:freeze) && Graphics.respond_to?(:brightness)
class << Graphics
  alias moe_hires_update update
  def update
    moe_hires_update
    begin
      MoeHiRes.update
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "hires.rb update")
      nil
    end
  end

  alias moe_hires_freeze freeze
  def freeze
    begin
      MoeHiRes.hide_all
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "hires.rb freeze")
    end
    moe_hires_freeze
  end

  # fadeout / fadein run their frames inside the engine, where the sharp
  # layers (windows of their own) would stay at full brightness: e.g. Cecil
  # left on the screen while the battle fades away after an escape. They go
  # for the fade (the game's own picture fades with the screen) and come back
  # with the next frame once it is over.
  if method_defined?(:fadeout)
    alias moe_hires_fadeout fadeout
    def fadeout(*a)
      __moe_a = [a]
      begin
        MoeHiRes.hide_all
      rescue StandardError => __moe_e
        MoeGuard.log(__moe_e, "hires.rb fadeout")
        a = __moe_a[0]
      end
      moe_hires_fadeout(*a)
    end
  end

  if method_defined?(:fadein)
    alias moe_hires_fadein fadein
    def fadein(*a)
      (MoeHiRes.hide_all rescue MoeGuard.log($!, "hires fadein"))
      r = moe_hires_fadein(*a)
      (MoeHiRes.update rescue MoeGuard.log($!, "hires fadein"))
      r
    end
  end

  if method_defined?(:transition)
    alias moe_hires_transition transition
    def transition(*a)
      (MoeHiRes.prepare rescue MoeGuard.log($!, "hires transition"))
      r = moe_hires_transition(*a)
      (MoeHiRes.update rescue MoeGuard.log($!, "hires transition"))   # show them the moment the fade ends
      r
    end
  end
end
end

if Bitmap.method_defined?(:clear_rect)
class Bitmap
  alias moe_hires_clear clear
  def clear(*a)
    __moe_a = [a]
    begin
      if @moe_faces
        MoeHiRes.forget_faces(self)
        @moe_faces.each { |f| MoeFwHi.drop(f) } if defined?(MoeFwHi)
      end
      @moe_faces = nil
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "hires.rb clear")
      a = __moe_a[0]
    end
    moe_hires_clear(*a)
  end

  alias moe_hires_clear_rect clear_rect
  def moe_hires_raw_clear_rect(*a)
    moe_hires_clear_rect(*a)
  end

  def clear_rect(*a)
    __moe_a = [a]
    begin
      if @moe_faces
        r = a[0].is_a?(Rect) ? [a[0].x, a[0].y, a[0].width, a[0].height] : a[0, 4]
        MoeHiRes.forget_faces(self, r)
        now = Graphics.frame_count
        @moe_faces.reject! do |f|
          gone = f[7] != now && MoeHiRes.inter([f[0], f[1], f[2], f[3]], r)
          MoeFwHi.drop(f) if gone && defined?(MoeFwHi)
          gone
        end
      end
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "hires.rb clear_rect")
      a = __moe_a[0]
    end
    moe_hires_clear_rect(*a)
  end
end
end

if defined?(Window_Base)
class Window_Base
  alias moe_hires_initialize initialize
  def initialize(*a)
    moe_hires_initialize(*a)
    begin
      MoeHiRes.register_window(self)
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "hires.rb initialize")
      nil
    end
  end

  if method_defined?(:draw_face_hue)
    alias moe_hires_draw_face_hue draw_face_hue
    def draw_face_hue(face_name, face_index, face_hue, x, y, enabled = true)
      moe_hires_draw_face_hue(face_name, face_index, face_hue, x, y, enabled)
      begin
        moe_hires_note_face(face_name, face_index, face_hue, x, y, enabled)
      rescue StandardError => __moe_e
        MoeGuard.log(__moe_e, "hires.rb draw_face_hue")
        nil
      end
    end
  elsif method_defined?(:draw_face)
    alias moe_hires_draw_face draw_face
    def draw_face(face_name, face_index, x, y, enabled = true)
      moe_hires_draw_face(face_name, face_index, x, y, enabled)
      begin
        moe_hires_note_face(face_name, face_index, 0, x, y, enabled)
      rescue StandardError => __moe_e
        MoeGuard.log(__moe_e, "hires.rb draw_face")
        nil
      end
    end
  end

  def moe_hires_note_face(face_name, face_index, face_hue, x, y, enabled)
    return unless face_index == 0 && face_hue.to_i == 0
    file = MoePictureOverride.resolve("Graphics/Faces/#{face_name}")
    crop = MoeFit::FACE_CROP[file]
    return unless crop
    moe_hires_note(x, y, 96, 96, enabled, file, [crop[0], crop[1], crop[2], crop[2]])
  rescue
    nil
  end

  # a picture with a MoeHiRes tag drawn into the contents at x, y
  def moe_hires_note_picture(bitmap, x, y)
    t = bitmap.instance_variable_get(:@moe_hi)
    return unless t
    moe_hires_note(x, y, bitmap.width, bitmap.height, true, t[0],
                   [t[1], t[2], bitmap.width / t[3], bitmap.height / t[3]])
  rescue
    nil
  end

  def moe_hires_note(x, y, w, h, enabled, file, src)
    MoeHiRes.forget_faces(contents, [x, y, w, h])
    list = contents.instance_variable_get(:@moe_faces) || []
    list.reject! { |f| f[0] == x && f[1] == y }
    list << [x, y, w, h, enabled, file, src]
    contents.instance_variable_set(:@moe_faces, list)
    MoeHiRes.register_face_window(self)
  end
end
end

# The menu's party list: the Mod Framework draws its faces with its own
# draw_face_hue (PartyFaces), which never reaches Window_Base's, so the faces
# there were not noted. A method of the class itself comes before any module
# the framework puts in later, and hands the drawing on to it.
if defined?(Window_MenuStatus) && Window_MenuStatus.method_defined?(:draw_face_hue)
class Window_MenuStatus
  def draw_face_hue(face_name, face_index, face_hue, x, y, enabled = true)
    super
    moe_hires_note_face(face_name, face_index, face_hue, x, y, enabled) if respond_to?(:moe_hires_note_face)
  end
end
end

if defined?(Sprite_Picture)
class Sprite_Picture
  alias moe_hires_update update
  def update
    moe_hires_update
    begin
      b = bitmap
      MoeHiRes.register_sprite(self) if b && !b.disposed? && b.instance_variable_get(:@moe_hi)
      @moe_real_op = opacity
      self.opacity = 0 if @moe_hide && MoeHiRes.hiding?
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "hires.rb update")
      nil
    end
  end
end
end

if defined?(Scene_Status) && Scene_Status.method_defined?(:moe_stand_refresh)
class Scene_Status
  alias moe_hires_stand_refresh moe_stand_refresh
  def moe_stand_refresh
    moe_hires_stand_refresh
    begin
      if @moe_stand
        @moe_stand.instance_variable_set(:@moe_composite, true)
        MoeHiRes.register_sprite(@moe_stand)
      end
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "hires.rb moe_stand_refresh")
      nil
    end
  end
end
end

module MoeStand
  def self.disk_file(actor)
    f = cecil_file(actor)
    return f if f
    nil
  end
end

#==============================================================================
# Shaking pictures: Cecil's lewd-skill cut-ins (ct_Hruka), BF CGs, the H scene
# pictures (face-ero), the H attack pictures (<race> h attack / h hit) and the
# insertion pictures (cecil vaginal / anal) shake for a moment each time they
# are shown (also each time a BF CG changes). The sharp copies shake with them.
#==============================================================================
module MoeShake
  NAMES  = /\A(ct_Hruka\d*|BF-(\d+|D)|face-ero\d*|[a-z]+ h (attack [ab]|hit( [ab])?)|cecil (vaginal|anal)( f|-m)?)\z/i
  FRAMES = 30    # how long it shakes (60 = 1 s)
  POWER  = 6     # how far at the start, in screen pixels (dies down)

  def self.target?(name)
    File.basename(name.to_s) =~ NAMES ? true : false
  end
end

if defined?(Game_Picture) && Game_Picture.method_defined?(:show)
class Game_Picture
  alias moe_shake_show show
  def show(name, *a)
    moe_shake_show(name, *a)
    begin
      @moe_shake = MoeShake.target?(name) ? MoeShake::FRAMES : 0
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "shake.rb show")
      nil
    end
  end

  alias moe_shake_erase erase
  def erase
    moe_shake_erase
    begin
      @moe_shake = 0
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "shake.rb erase")
      nil
    end
  end

  alias moe_shake_update update
  def update
    moe_shake_update
    begin
      @moe_shake -= 1 if @moe_shake && @moe_shake > 0
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "shake.rb update")
      nil
    end
  end

  # this frame's [dx, dy], or nil
  def moe_shake_offset
    left = @moe_shake.to_i
    return nil if left <= 0
    p = (MoeShake::POWER * left.to_f / MoeShake::FRAMES).ceil
    [rand(p * 2 + 1) - p, rand(p * 2 + 1) - p]
  end
end
end

if defined?(Sprite_Picture) && Sprite_Picture.method_defined?(:update)
  class Sprite_Picture
    alias moe_shake_sprite_update update
    def update
      moe_shake_sprite_update
      begin
        d = @picture && @picture.respond_to?(:moe_shake_offset) ? @picture.moe_shake_offset : nil
        if d && visible
          self.x += d[0]; self.y += d[1]
          @moe_shake_d = d
        else
          @moe_shake_d = nil
        end
      rescue StandardError => __moe_e
        MoeGuard.log(__moe_e, "shake.rb update")
        nil
      end
    end
  end
end

#==============================================================================
# The title screen: the game's title pictures themselves (Graphics/Titles1/
# bg001-bg005, the one the game picks for its progress) are replaced by the
# mod's: Patch/Cecil/Pictures/title-<bg>.png, or several title-<bg>-<N>.png
# (one of them at random). They have Cecil's silhouette and the mod's
# lettering in them (Cecil in front of the title's logo), so the game draws
# its own title screen as always (its menu above it). Without the file that
# title stays as it is.
#==============================================================================
module MoeTitle
  TITLES = "graphics/titles1/"

  # Graphics/Titles1/bg002 -> Patch/Cecil/Pictures/title-bg002.png (nil: none)
  def self.for(path)
    p = path.to_s
    return nil unless p.downcase.start_with?(TITLES)
    bg = File.basename(p).sub(/\.(png|jpe?g|bmp)\z/i, "")
    return nil if bg.empty?
    list = (Dir.glob(MoeHome::ROOT + "Pictures/title-*.png") rescue []).select do |f|
      File.basename(f, ".png") =~ /\Atitle-#{Regexp.escape(bg)}(-\d+)?\z/i && File.file?(f)
    end
    pick = list.sample
    note(p, pick, list.size)
    pick
  rescue
    nil
  end

  # One line per title picture the game asks for, into cecil_title_log.txt
  # (which picture the title got), so a title that stays the game's own can
  # be told apart: no file found, or the mod not asked at all.
  def self.note(path, pick, count)
    @noted ||= {}
    return if @noted[path]
    @noted[path] = true
    File.open("cecil_title_log.txt", "ab") do |f|
      f.write("#{Time.now} #{path} -> #{pick || 'the game\'s own'} (#{count} found in #{MoeHome::ROOT}Pictures)\n")
    end
  rescue
    nil
  end

  # The game may hold its title pictures already (shown before this mod was
  # read): forget them (not freed) so the next title loads the mod's.
  def self.forget_cached
    cache = Cache.instance_variable_get(:@cache)
    return unless cache.is_a?(Hash)
    cache.keys.each { |k| cache.delete(k) if (k.is_a?(Array) ? k[0] : k).to_s.downcase.start_with?(TITLES) }
  rescue
    nil
  end
end
MoeTitle.forget_cached

class << MoePictureOverride
  alias moe_title_resolve_now resolve_now
  def resolve_now(path)
    t = MoeTitle.for(path)
    t || moe_title_resolve_now(path)
  end
end
#==============================================================================
# A mysterious NPC in the Pocket Castle hall (map 228), with Black Alice's
# walking sprite; it only explains, and nobody speaks of who it is
# that tells, in its own words, how this world differs (the Cecil mod), with
# a choice for each topic. Its words: Patch/Cecil/Scenes/mirror_voice.txt
#   == 인사          said first
#   == <topic>       one choice each, in the order written (3 a page)
#   == 작별          said on leaving
# Inside a section, the scene file commands (@name, @face, @glass ...).
# No file: no NPC.
#==============================================================================
module MoeMirror
  MAP_ID  = 228
  X, Y    = 20, 33                 # by the entrance of the hall
  GRAPHIC = ["Chimera02_cip", 7]   # Black Alice on the map (the sheet her events use)
  FILE    = MoeHome::ROOT + "Scenes/mirror_voice.txt"
  PAGE    = 3                      # topics a page
  MORE    = "다른 이야기……"
  BYE     = "그만둔다"

  def self.c(code, indent, params)
    RPG::EventCommand.new(code, indent, params)
  end

  # [[title, text], ...] in the order written
  def self.sections
    return nil unless File.file?(FILE)
    text = File.open(FILE, "rb") { |f| f.read }.force_encoding("UTF-8")
    text = text[1..-1] if text[0] == "\uFEFF"
    out = []
    text.each_line do |raw|
      if raw =~ /\A==\s*(.+?)\s*\z/
        out << [$1, ""]
      elsif out.last
        out.last[1] << raw
      end
    end
    out
  rescue
    nil
  end

  def self.scene(text, indent)
    (MoeScene.load(nil, nil, text) || []).map { |cmd| c(cmd.code, cmd.indent + indent, cmd.parameters) }
  end

  # the topics' menu from page i on, at indent ind (inside the loop)
  def self.menu(topics, bye, i, ind)
    page = topics[i * PAGE, PAGE] || []
    last = (i + 1) * PAGE >= topics.size
    names = page.map { |t| t[0] } + [last ? BYE : MORE]
    l = [c(102, ind, [names, names.size])]   # cancel = the last choice
    page.each_with_index do |(name, text), j|
      l << c(402, ind, [j, name])
      l.concat(scene(text, ind + 1))
      l << c(0, ind + 1, [])
    end
    l << c(402, ind, [names.size - 1, names.last])
    if last
      l.concat(scene(bye, ind + 1))
      l << c(113, ind + 1, [])               # leave the loop
    else
      l.concat(menu(topics, bye, i + 1, ind + 1))
    end
    l << c(0, ind + 1, [])
    l << c(404, ind, [])
    l
  end

  def self.list
    secs = sections
    return nil unless secs && !secs.empty?
    hello = secs.find { |t, _| t == "인사" }
    bye_s = secs.find { |t, _| t == "작별" }
    topics = secs.reject { |t, _| t == "인사" || t == "작별" }
    l = hello ? scene(hello[1], 0) : []
    bye = bye_s ? bye_s[1] : ""
    l << c(112, 0, [])
    l.concat(menu(topics, bye, 0, 1))
    l << c(0, 1, [])
    l << c(413, 0, [])
    l << c(0, 0, [])
    l
  end

  def self.event(id)
    l = list
    return nil unless l
    e = RPG::Event.new(X, Y)
    e.id = id
    e.name = "MoeMirror"
    pg = e.pages[0]
    pg.graphic.character_name = GRAPHIC[0]
    pg.graphic.character_index = GRAPHIC[1]
    pg.step_anime = true
    pg.priority_type = 1
    pg.trigger = 0
    pg.list = l
    e
  rescue
    nil
  end
end

if defined?(Game_Map) && Game_Map.method_defined?(:setup_events)
class Game_Map
  alias moe_mirror_setup_events setup_events
  def setup_events
    moe_mirror_setup_events
    return unless @map_id == MoeMirror::MAP_ID && @events
    id = (@events.keys.max || 0) + 1
    e = MoeMirror.event(id)
    @events[id] = Game_Event.new(@map_id, e) if e
  rescue
    nil
  end
end
end
#==============================================================================
# Mod Framework windows (Equipment_Window and others): sharp pictures
#   - Cecil's stand for the current stage and outfit (standN / standN-nude)
#     for the Equipment window: MoeEquipStand.bitmap(actor), which the
#     Equipment_Window.rb that comes with this mod asks for.
#   - Pictures the framework draws in its windows are also drawn at the
#     monitor's resolution by MoeHiRes, when their file is on disk: Cecil's
#     pictures, and every character's Library art.
#   Only the framework's own classes are touched, and only once they exist;
#   without the Mod Framework nothing here does anything.
#==============================================================================
module MoeEquipStand
  MAX_W = 960
  MAX_H = 960
  KEEP  = 8
  @kept = []

  # Cecil's stand file for the current stage and outfit (standN, or
  # standN-nude while undressed); nil for anyone else, who keeps the Library art
  def self.file(actor)
    defined?(MoeStand) ? MoeStand.cecil_file(actor) : nil
  rescue
    nil
  end

  def self.mine?(file)
    f = file.to_s
    f.start_with?(MoeHome::ROOT + "Pictures/") && File.basename(f) =~ /\Astand\d+(-nude)?\.png\z/i
  end

  # the stand trimmed and smoothly shrunk, marked with its file for MoeHiRes;
  # kept, so drawing again reuses it
  def self.bitmap(file)
    stamp = File.mtime(file) rescue nil
    key = [file, stamp]
    found = @kept.find { |k, b| k == key && !b.disposed? }
    return found[1] if found
    src = Bitmap.new(file)
    part = MoeStand.trim(src)
    scale = [MAX_W.to_f / part.width, MAX_H.to_f / part.height, 1.0].min
    piece = Bitmap.new(part.width, part.height)
    piece.blt(0, 0, src, part)
    src.dispose
    w = [(part.width * scale).round, 1].max
    h = [(part.height * scale).round, 1].max
    bmp = scale < 1.0 ? MoeFit.shrink(piece, w, h) : piece
    piece.dispose unless bmp.equal?(piece)
    bmp.instance_variable_set(:@moe_hi, [file, part.x, part.y, scale])
    bmp.instance_variable_set(:@moe_equip_stand, true)
    @kept.push([key, bmp])
    @kept.shift[1].dispose while @kept.size > KEEP
    bmp
  rescue
    nil
  end
end

module MoeFwHi
  # where a Library art picture lies on disk, for MoeHiRes; nil when it is
  # only in the game's archive (nothing to gain then)
  def self.disk_file(folder, name)
    path = folder.to_s + name.to_s
    if defined?(MoePictureOverride)
      r = MoePictureOverride.resolve(path)
      return r if r != path && File.file?(r)
    end
    [".png", ".PNG"].map { |e| path + e }.find { |f| File.file?(f) }
  rescue
    nil
  end

  # marks a Library art picture with its file (framework use only: the game's
  # own pictures keep showing as before)
  def self.tag_art(actor, found)
    return unless found && found[0] && !found[0].disposed?
    bmp = found[0]
    return if bmp.instance_variable_get(:@moe_hi) || bmp.instance_variable_get(:@moe_ui_hi)
    e = NWConst::Library::ACTOR_IMAGE[actor.id]
    return unless e.is_a?(Array) && e[2].to_i == 0
    file = disk_file(e[0], e[1])
    bmp.instance_variable_set(:@moe_ui_hi, [file, 0, 0, 1.0]) if file
  rescue
    nil
  end

  # a face copied whole out of Cecil's face sheet: marked with the part of
  # her picture file it shows
  def self.tag_face(face, sheet, part)
    return unless face && !face.disposed? && sheet && !face.instance_variable_get(:@moe_hi)
    file = sheet.instance_variable_get(:@moe_face_file)
    crop = file && MoeFit::FACE_CROP[file]
    return unless crop && part.x == 0 && part.y == 0 && part.width == 96 && part.height == 96
    face.instance_variable_set(:@moe_hi, [file, crop[0], crop[1], 96.0 / crop[2]])
  rescue
    nil
  end

  # a picture drawn by a framework part: noted on the bitmap of the sprite
  # the part lies on, where MoeHiRes finds it
  # the part of the canvas a sharp picture is drawn over, copied (before it is
  # drawn, and after), so the game's blurry copy can be taken out while the
  # sharp one shows and put back after
  def self.grab(canvas, source, x, y, width, height)
    return nil unless source && !source.disposed? &&
                      (source.instance_variable_get(:@moe_hi) || source.instance_variable_get(:@moe_ui_hi))
    bmp = canvas.instance_variable_get(:@bitmap)
    return nil unless bmp && !bmp.disposed?
    r = Rect.new((canvas.instance_variable_get(:@left) + x).round, (canvas.instance_variable_get(:@top) + y).round, width.round, height.round)
    return nil if r.x < 0 || r.y < 0 || r.width <= 0 || r.height <= 0 || r.x + r.width > bmp.width || r.y + r.height > bmp.height
    copy = Bitmap.new(r.width, r.height)
    copy.blt(0, 0, bmp, r)
    [copy, bmp, r]
  rescue
    nil
  end

  def self.note(canvas, source, x, y, width, height, part, opacity, pre = nil)
    return unless defined?(MoeHiRes) && source && !source.disposed?
    t = source.instance_variable_get(:@moe_hi) || source.instance_variable_get(:@moe_ui_hi)
    return unless t && t[0]
    comp = canvas.instance_variable_get(:@component)
    rect = comp && comp.rect
    surf = comp && comp.surface
    sprite = surf && surf.instance_variable_get(:@sprite)
    return unless rect && sprite.is_a?(Sprite) && !sprite.disposed?
    b = sprite.bitmap
    return unless b && !b.disposed?
    bx = (rect.x - surf.x + x).round
    by = (rect.y - surf.y + y).round
    src = [t[1] + part.x / t[3], t[2] + part.y / t[3], part.width / t[3], part.height / t[3]]
    bg = fg = nil
    if pre
      bg, from, r = pre
      fg = Bitmap.new(r.width, r.height)
      fg.blt(0, 0, from, r)
    end
    list = b.instance_variable_get(:@moe_faces) || []
    list.select { |f| f[0] == bx && f[1] == by }.each { |f| MoeFwHi.drop(f) }
    list.reject! { |f| f[0] == bx && f[1] == by }
    list << [bx, by, width.round, height.round, opacity.nil? || opacity >= 255, t[0], src, Graphics.frame_count, bg, fg, false]
    b.instance_variable_set(:@moe_faces, list)
    MoeHiRes.register_note_sprite(sprite)
  rescue
    nil
  end

  def self.drop(f)
    [f[8], f[9]].each { |x| x.dispose if x.is_a?(Bitmap) && !x.disposed? }
  rescue
    nil
  end

  def self.install
    return true if @installed
    return false unless defined?(Mod_Framework::UI::Engine::Canvas) &&
                        defined?(Mod_Framework::UI::Engine::SpriteSurface)
    @installed = true
    eng = Mod_Framework::UI::Engine

    if eng::Canvas.method_defined?(:picture)
      eng::Canvas.class_eval do
        alias_method :moe_fwhi_picture, :picture
        def picture(source, x, y, width, height, part = source.rect, opacity = nil)
          pre = (MoeFwHi.grab(self, source, x, y, width, height) rescue nil)
          r = moe_fwhi_picture(source, x, y, width, height, part, opacity)
          (MoeFwHi.note(self, source, x, y, width, height, part, opacity, pre) rescue MoeGuard.log($!, "fw picture"))
          r
        end
      end
    end

    # names in framework windows (the Equipment window's title "루카 Lv 3")
    if eng::Canvas.method_defined?(:text) && defined?(MoeName)
      eng::Canvas.class_eval do
        alias_method :moe_fwhi_text, :text
        def text(x, y, width, height, text, *rest)
          moe_fwhi_text(x, y, width, height, (MoeName.convert(text) rescue text), *rest)
        end
      end
    end

    eng::SpriteSurface.class_eval do
      alias_method :moe_fwhi_initialize, :initialize
      def initialize(*a)
        moe_fwhi_initialize(*a)
        begin
          s = @sprite
          MoeHiRes.register_ui_sprite(s) if s && defined?(MoeHiRes)
        rescue StandardError => __moe_e
          MoeGuard.log(__moe_e, "fwhires.rb initialize")
          nil
        end
      end
    end

    # avatars (Battle_Dialogue's speaker faces and the like): a square face is
    # drawn from a copy of the face; the copy of Cecil's face is marked with
    # its file, so the note above draws it sharp
    if defined?(eng::Avatar) && eng::Avatar.respond_to?(:whole_face, true)
      class << eng::Avatar
        alias_method :moe_fwhi_whole_face, :whole_face
        def whole_face(sheet, part)
          face = moe_fwhi_whole_face(sheet, part)
          begin
            MoeFwHi.tag_face(face, sheet, part)
          rescue StandardError => __moe_e
            MoeGuard.log(__moe_e, "fwhires.rb whole_face")
          end
          face
        end
        private :whole_face
      end
    end

    # the Equipment window asks for Cecil's stand by its file
    if Mod_Framework::UI.respond_to?(:picture)
      class << Mod_Framework::UI
        alias_method :moe_fwhi_ui_picture, :picture
        def picture(file, *rest)
          if rest.all? { |v| !v } && (MoeEquipStand.mine?(file) rescue false)
            b = (MoeEquipStand.bitmap(file.to_s) rescue nil)
            return b if b
          end
          moe_fwhi_ui_picture(file, *rest)
        end
      end
    end

    if defined?(eng::Picture) && eng::Picture.respond_to?(:portrait)
      class << eng::Picture
        alias_method :moe_fwhi_portrait, :portrait
        # Cecil's "Library art" in framework windows (the Equipment window's
        # portrait) is her stand for the current stage and outfit
        def portrait(actor)
          file = (MoeEquipStand.file(actor) rescue nil)
          stand = file && (MoeEquipStand.bitmap(file) rescue nil)
          return [stand, stand.rect, 1.0] if stand
          r = moe_fwhi_portrait(actor)
          (MoeFwHi.tag_art(actor, r) rescue MoeGuard.log($!, "fw portrait"))
          r
        end
      end

      # and it fills the room from the top, cut where it sticks out (large, as
      # the Equipment window shows Library art), whatever Equipment_Window.rb asks
      eng::Picture.class_eval do
        if private_method_defined?(:fit) || method_defined?(:fit)
          alias_method :moe_fwhi_fit, :fit
          define_method(:fit) do |found|
            found && found[0] && found[0].instance_variable_get(:@moe_equip_stand) ? :cover : moe_fwhi_fit(found)
          end
          private :fit
        end
        if private_method_defined?(:anchor) || method_defined?(:anchor)
          alias_method :moe_fwhi_anchor, :anchor
          define_method(:anchor) do |found|
            found && found[0] && found[0].instance_variable_get(:@moe_equip_stand) ? :top : moe_fwhi_anchor(found)
          end
          private :anchor
        end
      end
    end
    true
  rescue
    true   # never try again after a failure
  end
end

MoeFwHi.install
if defined?(Scene_Base)
  class Scene_Base
    alias moe_fwhi_start start
    def start
      begin
        MoeFwHi.install
      rescue StandardError => __moe_e
        MoeGuard.log(__moe_e, "fwhires.rb start")
      end
      moe_fwhi_start
    end
  end
end

#==============================================================================
# YanPac Battle HUD (Window_YanPac_BattleStatus), when it is there: Cecil's
# face, sharp
#   The faces in its battle status draw a part of the face with their own
#   drawing, which MoeHiRes never heard of; that part is noted for it, so
#   Cecil's face there is drawn at the monitor's real resolution like in the
#   menus, with the HUD's name and gauges kept over it.
#==============================================================================

# YanPac Battle HUD: the part of the face it draws, noted for MoeHiRes
module MoeYanPacFace
  def self.install
    return true if @done
    return false unless defined?(Window_YanPac_BattleStatus) && Window_YanPac_BattleStatus.method_defined?(:draw_face)
    Window_YanPac_BattleStatus.class_eval do
      alias_method :moe_yp_draw_face, :draw_face
      def draw_face(face_name, face_index, dx, dy, enabled = true)
        moe_yp_draw_face(face_name, face_index, dx, dy, enabled)
        begin
          @moe_yp_noted = true if MoeYanPacFace.note(self, face_name, face_index, dx, dy, enabled)
        rescue StandardError => __moe_e
          MoeGuard.log(__moe_e, "yanpac.rb draw_face")
          nil
        end
      end

      # whichever way the face gets drawn (the HUD's own part of it, or the
      # whole face when another mod draws faces its own way), it is noted
      # and taken out right here, before the name and gauges are written
      def draw_actor_face(actor, x, y, enabled = true)
        @moe_yp_in_face = true
        @moe_yp_noted = false
        super
        @moe_yp_in_face = false
        MoeYanPacFace.note_whole(self, actor.face_name, actor.face_index, x, y, enabled) unless @moe_yp_noted
      ensure
        @moe_yp_in_face = false
      end

      # the usual note of a whole face is left to the above
      def moe_hires_note_face(*a)
        return if @moe_yp_in_face
        super
      end
    end
    @done = true
  rescue
    @done = true
    false
  end

  # a whole 96x96 face drawn at x, y
  def self.note_whole(win, face_name, face_index, x, y, enabled)
    return false unless face_index.to_i == 0
    file = MoePictureOverride.resolve("Graphics/Faces/#{face_name}")
    crop = MoeFit::FACE_CROP[file]
    return false unless crop
    win.instance_variable_set(:@moe_face_overs, true)
    win.send(:moe_hires_note, x, y, 96, 96, enabled, file, [crop[0], crop[1], crop[2], crop[2]])
    MoeHiRes.keep_face(win.contents, x, y, 96, 96) if MoeHiRes.hiding?
    true
  rescue
    false
  end

  # the same part the HUD cuts from the 96x96 face: fx..fx+fw, 2..94
  def self.note(win, face_name, face_index, dx, dy, enabled)
    return false unless face_index.to_i == 0
    # the HUD writes the name and gauges over the face: they go over the sharp one
    win.instance_variable_set(:@moe_face_overs, true)
    file = MoePictureOverride.resolve("Graphics/Faces/#{face_name}")
    crop = MoeFit::FACE_CROP[file]
    return unless crop
    iw = win.item_rect(0).width
    fx = [(96 - iw + 1) / 2, 0].max
    fw = [iw - 4, 92].min
    return unless fw > 0
    s = crop[2] / 96.0
    win.send(:moe_hires_note, dx, dy, fw, 92, enabled, file, [crop[0] + fx * s, crop[1] + 2 * s, fw * s, 92 * s])
    # the blurry face out of the window now, before the HUD writes the name and
    # gauges over it (it goes back under them whenever the sharp one is off)
    MoeHiRes.keep_face(win.contents, dx, dy, fw, 92) if MoeHiRes.hiding?
    true
  rescue
    false
  end
end

MoeYanPacFace.install

if defined?(Scene_Battle) && Scene_Battle.method_defined?(:create_all_windows)
class Scene_Battle
  alias moe_yp_create_all_windows create_all_windows
  def create_all_windows
    begin
      MoeYanPacFace.install
    rescue StandardError => __moe_e
      MoeGuard.log(__moe_e, "yanpac.rb create_all_windows")
    end
    moe_yp_create_all_windows
  end
end
end

#==============================================================================
# Diagnostic: writes crashes to cecil_errors.txt (next to Game.exe) in a way
# that cannot fail on text encodings, before the game's own error handling.
#==============================================================================
module ErrorLogWriter
  class << self
    alias moe_cecil_write write
    def write(errobj)
      begin
        File.open("cecil_errors.txt", "ab") do |f|
          bin = lambda { |s| t = s.to_s.dup; t.force_encoding("ASCII-8BIT") rescue nil; t }
          f.write(bin.call("*Error #{Time.now}\n"))
          f.write(bin.call("Exception : #{errobj.class}\n"))
          f.write(bin.call(errobj.message) + bin.call("\n"))
          trace = errobj.backtrace || $@ || []
          trace.each do |line|
            l = bin.call(line)
            if l =~ /\{(\d+)\}/ && $RGSS_SCRIPTS && $RGSS_SCRIPTS[$1.to_i]
              l = l + bin.call("  [" ) + bin.call($RGSS_SCRIPTS[$1.to_i][1]) + bin.call("]")
            end
            f.write(l + bin.call("\n"))
          end
          f.write(bin.call("\n"))
        end
      rescue Exception
      end
      moe_cecil_write(errobj)
    end
  end
end

# Load once (the standalone Chaos file and the copy inside Cecil.rb may both be there)
unless $MOE_CHAOS_ALICE_LOADED
$MOE_CHAOS_ALICE_LOADED = true
#==============================================================================
# Chaos Black Alice (new transformation for the ally Black Alice)
#------------------------------------------------------------------------------
#   * Adds a new form actor (ID 3150) as a sub-persona of Alicetromeria (45),
#     built from the game's own "Third God" Black Alice (713) and tuned to the
#     level of Chaosfeeze (686) / Chaos Ilias (30).
#     The original actors are not modified.
#   * CG: 80_alice8th6_st01 (the Black Alice defeated in the Chaos Black Mansion)
#   * Unlock: Chaos route, Black Mansion deepest floor (map 1803 event 10),
#     after Black Alice and Idea Lucas are defeated and her power is inherited.
#     The ally Black Alice transforms on the spot, and the
#     "검은 앨리스 (혼돈 형태)" option appears in her form menu (Pocket Castle).
#==============================================================================
module MoeChaosAlice
  NEW_ID    = 3150
  BASE_ID   = 713          # "제 3의 신" Black Alice (template, not modified)
  OWNER_ID  = 45           # Alicetromeria (main persona of Black Alice)
  SWITCH    = 7151         # 混沌黒のアリスチェンジ可能 (exists in game, never set)
  OLD_FORM  = 712          # the menu's "혼돈 형태" entry calls this id
  MAP_ID    = 1803
  EVENT_ID  = 10
  ANCHOR    = "검은 앨리스의 힘 일부가, 이쪽의 검은 앨리스에게 계승되었다!"
  CG        = ["Graphics/Pictures/", "80_alice8th6_st01", 0, 0, -20, 0.9]

  NOTE = <<-'NOTE'
<カテゴリー：요마>
<カテゴリー：아포토시스>
<特殊カテゴリー 12,35,37,41,42>
<ナワバリ:278-8-11>
<初期サブクラス 7452>
<TP基本値 5>
<TPLv補正 30>
<TPLv100補正 30>
<開始時TP 50%>
<経験値曲線 389>
<スキル変化 3147-3279>
<誘惑時使用スキル:5462>
<固有習得 1-491,1-1674,1-1675,45-1543,50-1683,53-492,55-1684>
<人間時追加特徴 396>
<副人格：ID=45>
<TP消費率 150%>
<属性追加 1,50>
<属性追加 9,49>
<属性追加 10,50>
<属性強化 49-100,50-100>
<属性貫通 9,10,49,50>
<スキルタイプ強化 8-100,9-100,23-100,24-100,26-100,27-100,55-100>
<スキルタイプ強化 70-150>
<武器ボーナス取得 5,9>
<スキルチェーン 22,23,24,70>
<スキルチェーン 26,23,24,70>
<スキルチェーン 22,27,24,70>
<スキルチェーン 26,27,24,70>
<チェーン消費軽減 50%>
<イラスト:瀬戸内>
<表示ID:45.006>
  NOTE

  ABILITY = ["8대 마왕·혼돈의 모습",
    "2회 행동",
    "모든 소비 MP 및 SP가 1.5배가 됨",
    "첨검·도를 장비 가능",
    "「첨검 기술」「도검 기술」「흑마법」「시마법」「신성 기술」「어둠 기술」「촉수 기술」「카오스」를 사용 가능",
    "물리·어둠 속성에 종언 속성, 성 속성에 영겁 속성을 부여",
    "영겁·종언 속성 공격의 위력 궁극 상승 및 내성 관통",
    "위 스킬들의 위력이 궁극 상승",
    "「카오스」의 위력이 증폭된다",
    "영겁·종언 속성 받는 데미지 반감",
    "「백마법or신성 기술」→「흑마법or어둠 기술」→「시마법」→「카오스」 순서로 체인 발동 가능",
  ]

  def self.feature(code, data_id, value)
    RPG::BaseItem::Feature.new(code, data_id, value)
  end

  def self.build_actor
    base = $data_actors[BASE_ID]
    return unless base
    a = Marshal.load(Marshal.dump(base))
    a.id = NEW_ID
    a.name = base.name
    a.nickname = base.nickname
    a.note = NOTE
    fs = a.instance_variable_get(:@features).reject { |f| f.code == 23 && f.data_id == 4 }
    fs.reject! { |f| f.code == 11 && [9, 10].include?(f.data_id) }   # no holy/dark immunity
    fs << feature(23, 4, 1.5)                       # MP/SP cost x1.5
    [5, 9].each { |w| fs << feature(51, w, 0) }     # rapier, katana
    [8, 9, 55].each do |t|                          # skill types not in the template
      fs << feature(41, t, 0) unless fs.any? { |f| f.code == 41 && f.data_id == t }
    end
    a.instance_variable_set(:@features, fs)
    a.note_analyze
    a.setting_feature_data if a.respond_to?(:setting_feature_data)
    $data_actors[NEW_ID] = a
    lib = NWConst::Library
    lib::ACTOR_IMAGE[NEW_ID] = CG if defined?(lib::ACTOR_IMAGE)
    lib::ACTOR_FIX_ABILITY[NEW_ID] = ABILITY if defined?(lib::ACTOR_FIX_ABILITY)
  rescue => e
    p "MoeChaosAlice: #{e.class} #{e.message}" if $TEST
  end

  def self.unlocked?
    $game_switches[SWITCH]
  end

  def self.unlock
    $game_switches[SWITCH] = true
  end

  def self.ally?
    $game_party.exist_all_actor_id?(OWNER_ID)
  end

  def self.transform
    $game_party.persona_change(NEW_ID) if $data_actors[NEW_ID]
  end

  def self.c(code, indent, params)
    RPG::EventCommand.new(code, indent, params)
  end

  def self.inject(list)
    i = list.index { |cmd| cmd.code == 401 && cmd.parameters[0] == ANCHOR }
    return list unless i
    add = [
      c(355, 0, ["MoeChaosAlice.unlock"]),
      c(111, 0, [12, "MoeChaosAlice.ally?"]),
      c(101, 1, ["", 0, 0, 2]),
      c(401, 1, ["이어받은 혼돈의 힘이, 검은 앨리스의 모습을 바꾸어 간다――"]),
      c(355, 1, ["MoeChaosAlice.transform"]),
      c(101, 1, ["", 0, 0, 2]),
      c(401, 1, ["검은 앨리스는 「혼돈 형태」로 변화했다!"]),
      c(0, 1, []),
      c(412, 0, []),
    ]
    list[0..i] + add + list[(i + 1)..-1]
  end
end

module DataManager
  class << self
    alias moe_chaos_alice_load_normal_database load_normal_database
    def load_normal_database
      moe_chaos_alice_load_normal_database
      begin
        MoeChaosAlice.build_actor
      rescue StandardError => e
        MoeGuard.log(e, "chaos build_actor") if defined?(MoeGuard)
      end
    end
  end
end

class Game_Interpreter
  alias moe_chaos_alice_setup setup
  def setup(list, event_id = 0)
    if list && event_id == MoeChaosAlice::EVENT_ID && $game_map.map_id == MoeChaosAlice::MAP_ID
      list = (MoeChaosAlice.inject(list) rescue list)
    end
    moe_chaos_alice_setup(list, event_id)
  end

  # The form menu's "혼돈 형태" entry -> the new Chaos form
  alias moe_chaos_alice_persona_change persona_change
  def persona_change(persona_id)
    if persona_id == MoeChaosAlice::OLD_FORM && (MoeChaosAlice.unlocked? rescue false) && $data_actors[MoeChaosAlice::NEW_ID]
      persona_id = MoeChaosAlice::NEW_ID
    end
    moe_chaos_alice_persona_change(persona_id)
  end
end
end
end
