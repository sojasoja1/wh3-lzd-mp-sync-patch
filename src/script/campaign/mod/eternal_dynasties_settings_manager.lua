
local CONFIG_FILE_PATH = "eternal_dynasties_settings.cfg";

local m_SettingsCollection = {};
local m_SettingsCollectionLoaded = false;

-- object to store setting values
local SettingInfo = {
    SettingKey="",
    SettingValue=0
};

function SettingInfo:new(obj)

    obj = obj or {};
    setmetatable(obj, self);
    self.__index = self;

    return obj;
end

-- --------------------------------------------------------
-- eternal_dynasties_settings_manager
-- --------------------------------------------------------
-- The constructor for the class. Must match the name of the lua file for it to be processed correctly.
-- ------------------------------------------------------------------------------------------------------
function eternal_dynasties_settings_manager()

end

-- --------------------------------------------------------
-- GetSettingsFileExists
-- --------------------------------------------------------
-- Determines if the configuration settings file exists.
-- ------------------------------------------------------------------------------------------------------
function GetSettingsFileExists()

    local file_exists = false;
    local file = io.open(CONFIG_FILE_PATH, "r");
    
    if (file) then
        io.close(file);
        file_exists = true;
    end

    return file_exists;
end

-- --------------------------------------------------------
-- GetConfigurationSettingValueByKey
-- --------------------------------------------------------
-- Searches for the configuration setting with the specified key. Returns 1 by default which is used by 
-- the settings to indicate that a ui component or screen is turned on, which they are when the mod is first used.
-- ------------------------------------------------------------------------------------------------------
function GetConfigurationSettingValueByKey(key)

    local value = 1;

    for _, setting in ipairs(m_SettingsCollection) do
        if setting.SettingKey == key then
            value = setting.SettingValue;
            break;
        end
    end
    
    return value;
end

-- --------------------------------------------------------
-- UpdateConfigurationSettingWithKey
-- --------------------------------------------------------
-- Searches for the configuration setting with the specified key and updates it's value to the one passed in.
-- ------------------------------------------------------------------------------------------------------
function UpdateConfigurationSettingWithKey(key, new_value)

    for _, setting in ipairs(m_SettingsCollection) do
        if setting.SettingKey == key then
            setting.SettingValue = new_value;
            break;
        end
    end

end

-- --------------------------------------------------------
-- LoadSettingFromLine
-- --------------------------------------------------------
-- Uses the line read in from the io stream and splits it in two using the "=" characeter. The two parts
-- are then applied to the key and value of a new SettingInfo object.
-- ------------------------------------------------------------------------------------------------------
function LoadSettingFromLine(line)

    local values = SplitDataStringByDelimiter(line, "=");
    
    table.insert(m_SettingsCollection, SettingInfo:new {
        SettingKey=values[0],
        SettingValue=tonumber(values[1])
    });

end

-- --------------------------------------------------------
-- LoadSettingsFromFile
-- --------------------------------------------------------
-- Loads the configuration file's contents into a collection of SettingInfo objects.
-- ------------------------------------------------------------------------------------------------------
function LoadSettingsFromFile()

    if m_SettingsCollectionLoaded then
        return;
    end

    m_SettingsCollection = {};
    
    -- determine if the file exists (will not first time the mod is used) setting the loaded flag to false if no file
    if not GetSettingsFileExists() then
        m_SettingsCollectionLoaded = false;
        return;
    end
    
    -- open the io stream and read in the first line
    local file = io.open(CONFIG_FILE_PATH, "r");
    local line = file:read("*line");
    
    while line do
        -- create a new SettingInfo object for the line and then attempt to read the next
        LoadSettingFromLine(line);
        line = file:read("*line");
    end
    
    -- ensure we close the io stream
    io.close(file);
    
    m_SettingsCollectionLoaded = true;
    
end

-- --------------------------------------------------------
-- LoadSettingDefaults
-- --------------------------------------------------------
-- Loads the default values for the configuration settings. Will be called if the file could not be found.
-- ------------------------------------------------------------------------------------------------------
function LoadSettingDefaults()

    if m_SettingsCollectionLoaded then
        return;
    end

    m_SettingsCollection = {};

    table.insert(m_SettingsCollection, SettingInfo:new {
        SettingKey="Lizardmen-ShowWelcomeScreen",
        SettingValue=1
    });
    
    table.insert(m_SettingsCollection, SettingInfo:new {
        SettingKey="Lizardmen-AutoLiberateCapturedSpawningPools",
        SettingValue=1
    });
    
    m_SettingsCollectionLoaded = true;

end

-- --------------------------------------------------------
-- LoadConfigurationSettings
-- --------------------------------------------------------
-- Attempt to load the settings from the configuration file. If we are unable to do so load the default values.
-- ------------------------------------------------------------------------------------------------------
function LoadConfigurationSettings()

    m_SettingsCollectionLoaded = false;

    -- [MP SYNC PATCH] Always use identical built-in defaults in multiplayer so
    -- differing local eternal_dynasties_settings.cfg files cannot cause desyncs.
    if cm:is_multiplayer() then
        LoadSettingDefaults();
        return;
    end

    -- attempt to load the settings from the configuration file
    LoadSettingsFromFile();

    if not m_SettingsCollectionLoaded then
        LoadSettingDefaults();
    end

end

-- --------------------------------------------------------
-- SaveSettingsToFile
-- --------------------------------------------------------
-- Saves the values in the SettingInfo collection to the configuration file.
-- ------------------------------------------------------------------------------------------------------
function SaveSettingsToFile()

    -- open the io stream to write with
    local file = io.open(CONFIG_FILE_PATH, "w+");
    
    -- create a new line in the file for each SettingInfo object
    for _, setting in ipairs(m_SettingsCollection) do
        file:write(setting.SettingKey .. "=" .. setting.SettingValue, "\n");
    end
    
    -- ensure the io stream is closed
    file:close();

end

